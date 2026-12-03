#!/usr/bin/env bash
# Runs INSIDE the control-plane VM as root. kubeadm init + CNI + add-ons.
# Usage: init-cp.sh <cluster-name lab-main|lab-upgrade> <k8s-version> <pod-cidr> <cilium|calico>
set -euo pipefail
[[ $(hostname) == lab-* ]] || { echo "refusing: not a lab VM" >&2; exit 1; }
CLUSTER=$1 K8S_VER=$2 POD_CIDR=$3 CNI=$4
[[ $CLUSTER == lab-* ]] || { echo "cluster name must start with lab-" >&2; exit 1; }
# shellcheck source=../../versions.env
. /opt/lab/versions.env
ARCH=$(dpkg --print-architecture)
IP=$(ip -4 route get 1.1.1.1 | awk '{for(i=1;i<=NF;i++) if($i=="src") print $(i+1)}')
export KUBECONFIG=/etc/kubernetes/admin.conf

fetch() { curl -fsSL --retry 5 --retry-delay 3 -o "$2" "$1"; echo "$3  $2" | sha256sum -c --quiet - || { echo "checksum mismatch: $1" >&2; exit 1; }; }

if [[ ! -f /etc/kubernetes/admin.conf ]]; then
  SKIP=""; [[ $CNI == cilium ]] && SKIP=$'skipPhases:\n  - addon/kube-proxy'
  cat >/root/kubeadm-config.yaml <<EOF
apiVersion: kubeadm.k8s.io/v1beta4
kind: InitConfiguration
localAPIEndpoint:
  advertiseAddress: $IP
nodeRegistration:
  name: $(hostname)
  criSocket: unix:///run/containerd/containerd.sock
patches:
  directory: /opt/lab/cluster/kubeadm-patches
$SKIP
---
apiVersion: kubeadm.k8s.io/v1beta4
kind: ClusterConfiguration
clusterName: $CLUSTER
kubernetesVersion: v$K8S_VER
controlPlaneEndpoint: $IP:6443
networking:
  podSubnet: $POD_CIDR
  serviceSubnet: $SERVICE_CIDR
apiServer:
  certSANs: [$(hostname), $IP, 127.0.0.1]
---
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
cgroupDriver: systemd
serverTLSBootstrap: false
EOF
  kubeadm init --config /root/kubeadm-config.yaml --upload-certs
fi

# kubeconfig for the in-VM exam user, context renamed to the cluster name
install -d -o ubuntu -g ubuntu /home/ubuntu/.kube
cp /etc/kubernetes/admin.conf /tmp/admin.conf
# unique context AND user names, so merging both clusters' kubeconfigs doesn't collide
sed -i -e "s/kubernetes-admin@$CLUSTER/$CLUSTER/g" -e "s/kubernetes-admin/$CLUSTER-admin/g" /tmp/admin.conf
install -m 600 -o ubuntu -g ubuntu /tmp/admin.conf "/home/ubuntu/.kube/config-$CLUSTER"
rm /tmp/admin.conf

# --- helm (pinned binary, needed for exam tasks too) ---
if ! grep -q "v$HELM_VERSION" <<<"$(helm version --short 2>/dev/null)"; then
  sha_var="HELM_SHA256_$ARCH"
  fetch "https://get.helm.sh/helm-v$HELM_VERSION-linux-$ARCH.tar.gz" /tmp/helm.tgz "${!sha_var}"
  tar -C /tmp -xzf /tmp/helm.tgz && install -m 0755 "/tmp/linux-$ARCH/helm" /usr/local/bin/helm && rm -rf /tmp/helm.tgz "/tmp/linux-$ARCH"
fi

# --- etcdctl / etcdutl (pinned, for backup/restore tasks) ---
if ! grep -q "$ETCD_VERSION" <<<"$(etcdctl version 2>/dev/null)"; then
  sha_var="ETCD_SHA256_$ARCH"
  fetch "https://github.com/etcd-io/etcd/releases/download/v$ETCD_VERSION/etcd-v$ETCD_VERSION-linux-$ARCH.tar.gz" /tmp/etcd.tgz "${!sha_var}"
  tar -C /tmp -xzf /tmp/etcd.tgz
  install -m 0755 "/tmp/etcd-v$ETCD_VERSION-linux-$ARCH/etcdctl" "/tmp/etcd-v$ETCD_VERSION-linux-$ARCH/etcdutl" /usr/local/bin/
  rm -rf /tmp/etcd.tgz "/tmp/etcd-v$ETCD_VERSION-linux-$ARCH"
fi

# --- CNI ---
if [[ $CNI == cilium ]]; then
  fetch "https://github.com/kubernetes-sigs/gateway-api/releases/download/v$GATEWAY_API_VERSION/standard-install.yaml" \
    /tmp/gw.yaml "$GATEWAY_API_SHA256"
  kubectl apply --server-side -f /tmp/gw.yaml >/dev/null
  if ! helm status cilium -n kube-system >/dev/null 2>&1; then
    helm repo add cilium https://helm.cilium.io >/dev/null 2>&1 || true
    helm repo update cilium >/dev/null
    rm -f /tmp/cilium-*.tgz
    helm pull cilium/cilium --version "$CILIUM_VERSION" -d /tmp
    echo "$CILIUM_CHART_DIGEST  /tmp/cilium-$CILIUM_VERSION.tgz" | sha256sum -c --quiet -
    helm install cilium "/tmp/cilium-$CILIUM_VERSION.tgz" -n kube-system \
      --set kubeProxyReplacement=true \
      --set k8sServiceHost="$IP" --set k8sServicePort=6443 \
      --set ipam.mode=kubernetes \
      --set operator.replicas=1 \
      --set ingressController.enabled=true --set ingressController.loadbalancerMode=shared \
      --set gatewayAPI.enabled=true \
      --set hubble.enabled=false
  fi
else
  fetch "https://raw.githubusercontent.com/projectcalico/calico/v$CALICO_VERSION/manifests/calico.yaml" \
    /tmp/calico.yaml "$CALICO_MANIFEST_SHA256"
  sed -i -e 's|# - name: CALICO_IPV4POOL_CIDR|- name: CALICO_IPV4POOL_CIDR|' \
         -e "s|#   value: \"192.168.0.0/16\"|  value: \"$POD_CIDR\"|" /tmp/calico.yaml
  grep -q "value: \"$POD_CIDR\"" /tmp/calico.yaml || { echo "failed to set Calico pool CIDR" >&2; exit 1; }
  cp /tmp/calico.yaml /root/calico.yaml
  kubectl apply -f /tmp/calico.yaml >/dev/null
fi
echo "init done: $CLUSTER on $IP ($CNI)"
