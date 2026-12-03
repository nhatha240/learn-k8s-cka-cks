#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
set -e
REPO="deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v$TO_MINOR/deb/ /"
prep_repo() {   # prep_repo <node>: point apt at the new minor and print the package version
  on_node "$1" "curl -fsSL https://pkgs.k8s.io/core:/stable:/v$TO_MINOR/deb/Release.key | gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
    echo '$REPO' >/etc/apt/sources.list.d/kubernetes.list
    apt-get update -qq >/dev/null"
}
pkgver() { on_node "$1" "apt-cache madison kubeadm | awk '\$3 ~ /^$TO-/ && !f {print \$3; f=1}'"; }

# --- control plane
prep_repo lab-upg-cp; V=$(pkgver lab-upg-cp)
on_node lab-upg-cp "apt-mark unhold kubeadm >/dev/null && apt-get install -y -qq kubeadm=$V >/dev/null && apt-mark hold kubeadm >/dev/null
  kubeadm upgrade apply v$TO -y"
k drain lab-upg-cp --ignore-daemonsets --delete-emptydir-data --timeout=180s
on_node lab-upg-cp "apt-mark unhold kubelet kubectl >/dev/null && apt-get install -y -qq kubelet=$V kubectl=$V >/dev/null && apt-mark hold kubelet kubectl >/dev/null
  systemctl daemon-reload && systemctl restart kubelet"
# the kubelet restart recreates the control-plane static pods: wait for the API before talking to it again
api_up() { [[ $(k get --raw /readyz --request-timeout=5s 2>/dev/null) == ok ]]; }
eventually 300 api_up
k uncordon lab-upg-cp
# --- worker
prep_repo lab-upg-w1
on_node lab-upg-w1 "apt-mark unhold kubeadm >/dev/null && apt-get install -y -qq kubeadm=$V >/dev/null && apt-mark hold kubeadm >/dev/null
  kubeadm upgrade node"
k drain lab-upg-w1 --ignore-daemonsets --delete-emptydir-data --timeout=180s
on_node lab-upg-w1 "apt-mark unhold kubelet kubectl >/dev/null && apt-get install -y -qq kubelet=$V kubectl=$V >/dev/null && apt-mark hold kubelet kubectl >/dev/null
  systemctl daemon-reload && systemctl restart kubelet"
eventually 300 api_up
k uncordon lab-upg-w1
