#!/usr/bin/env bash
# Runs INSIDE a lab VM as root. Prepares a kubeadm node.
# Usage: prep.sh <k8s-version e.g. 1.37.3> <k8s-minor e.g. 1.37>
set -euo pipefail
[[ $(hostname) == lab-* ]] || { echo "refusing: not a lab VM ($(hostname))" >&2; exit 1; }
K8S_VER=$1 K8S_MIN=$2
# shellcheck source=../../versions.env
. /opt/lab/versions.env
export DEBIAN_FRONTEND=noninteractive
ARCH=$(dpkg --print-architecture)

fetch() {  # fetch <url> <dest> <sha256>
  curl -fsSL --retry 5 --retry-delay 3 -o "$2" "$1"
  echo "$3  $2" | sha256sum -c --quiet - || { echo "checksum mismatch: $1" >&2; exit 1; }
}

# --- kernel prerequisites ---
swapoff -a; sed -i '/\sswap\s/d' /etc/fstab
cat >/etc/modules-load.d/k8s.conf <<EOF
overlay
br_netfilter
EOF
modprobe overlay; modprobe br_netfilter
cat >/etc/sysctl.d/99-k8s.conf <<EOF
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
fs.inotify.max_user_instances       = 512
fs.inotify.max_user_watches         = 524288
EOF
sysctl --system >/dev/null

apt-get update -qq
apt-get install -y -qq apt-transport-https ca-certificates curl gpg jq bash-completion \
  apparmor-utils auditd conntrack socat ethtool ebtables >/dev/null

# --- containerd + runc (pinned static binaries) ---
if ! command -v containerd >/dev/null || ! grep -q "v$CONTAINERD_VERSION" <<<"$(containerd --version)"; then
  sha_var="CONTAINERD_SHA256_$ARCH"; fetch \
    "https://github.com/containerd/containerd/releases/download/v$CONTAINERD_VERSION/containerd-$CONTAINERD_VERSION-linux-$ARCH.tar.gz" \
    /tmp/containerd.tgz "${!sha_var}"
  tar -C /usr/local -xzf /tmp/containerd.tgz && rm /tmp/containerd.tgz
  fetch "https://raw.githubusercontent.com/containerd/containerd/v$CONTAINERD_VERSION/containerd.service" \
    /etc/systemd/system/containerd.service "$CONTAINERD_UNIT_SHA256"
  sha_var="RUNC_SHA256_$ARCH"; fetch \
    "https://github.com/opencontainers/runc/releases/download/v$RUNC_VERSION/runc.$ARCH" /tmp/runc "${!sha_var}"
  install -m 0755 /tmp/runc /usr/local/sbin/runc && rm /tmp/runc
fi
mkdir -p /etc/containerd
containerd config default >/etc/containerd/config.toml
# systemd cgroup driver for runc (containerd 2.x config layout)
sed -i "s/SystemdCgroup = false/SystemdCgroup = true/" /etc/containerd/config.toml
grep -q 'SystemdCgroup = true' /etc/containerd/config.toml || \
  sed -i "/plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.runc.options\]/a\            SystemdCgroup = true" /etc/containerd/config.toml
systemctl daemon-reload
systemctl enable --now containerd >/dev/null
systemctl restart containerd

# --- kubeadm / kubelet / kubectl from pkgs.k8s.io (signed repo, pinned version) ---
mkdir -p /etc/apt/keyrings
curl -fsSL "https://pkgs.k8s.io/core:/stable:/v$K8S_MIN/deb/Release.key" | gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v$K8S_MIN/deb/ /" \
  >/etc/apt/sources.list.d/kubernetes.list
apt-get update -qq
PKG_VER=$(apt-cache madison kubeadm | awk -v v="$K8S_VER" '$3 ~ "^"v"-" && !f {print $3; f=1}')
[[ -n $PKG_VER ]] || { echo "kubeadm $K8S_VER not found in pkgs.k8s.io v$K8S_MIN" >&2; exit 1; }
apt-mark unhold kubeadm kubelet kubectl >/dev/null 2>&1 || true
CRI_VER=$(apt-cache madison cri-tools | awk -v v="$K8S_MIN" '$3 ~ "^"v"\\." && !f {print $3; f=1}')
apt-get install -y -qq --allow-downgrades "kubeadm=$PKG_VER" "kubelet=$PKG_VER" "kubectl=$PKG_VER" \
  ${CRI_VER:+"cri-tools=$CRI_VER"} >/dev/null
[[ -n $CRI_VER ]] || apt-get install -y -qq cri-tools >/dev/null
apt-mark hold kubeadm kubelet kubectl cri-tools >/dev/null
cat >/etc/crictl.yaml <<EOF
runtime-endpoint: unix:///run/containerd/containerd.sock
image-endpoint: unix:///run/containerd/containerd.sock
EOF
systemctl enable kubelet >/dev/null

# --- exam-like shell for the ubuntu user ---
cat >/etc/profile.d/lab-k8s.sh <<'EOF'
alias k=kubectl
source <(kubectl completion bash) 2>/dev/null
complete -o default -F __start_kubectl k
export do="--dry-run=client -o yaml" now="--force --grace-period 0"
EOF
echo "prep done: $(hostname) kubeadm $PKG_VER containerd $CONTAINERD_VERSION"
