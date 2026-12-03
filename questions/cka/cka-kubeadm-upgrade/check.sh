#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
kubelet_is() { [[ "$(k get node "$1" -o jsonpath='{.status.nodeInfo.kubeletVersion}' 2>/dev/null)" == "v$TO" ]]; }
cp_images_upgraded() {
  local n
  n=$(k -n kube-system get pods -l 'component in (kube-apiserver,kube-controller-manager,kube-scheduler)' \
        -o jsonpath='{range .items[*]}{.spec.containers[0].image}{"\n"}{end}' | grep -c ":v$TO\$")
  [[ $n == 3 ]]
}
kubectl_is() { on_node "$1" "kubectl version --client -o json | grep -q '\"gitVersion\": \"v$TO\"'"; }
held() { [[ "$(on_node "$1" "apt-mark showhold" | grep -cE '^(kubeadm|kubelet|kubectl)$')" == 3 ]]; }
nodes_ready_schedulable() {
  [[ "$(k get nodes --no-headers | grep -c ' Ready ')" == 2 ]] &&
  [[ -z "$(k get nodes -o jsonpath='{.items[*].spec.unschedulable}')" ]]
}

check "control-plane components run v$TO" eventually 60 cp_images_upgraded
check "kubeadm on lab-upg-cp is v$TO" on_node lab-upg-cp "kubeadm version -o short | grep -qx v$TO"
check "kubelet on lab-upg-cp reports v$TO" eventually 60 kubelet_is lab-upg-cp
check "kubelet on lab-upg-w1 reports v$TO" eventually 60 kubelet_is lab-upg-w1
check "kubectl on lab-upg-cp is v$TO" kubectl_is lab-upg-cp
check "kubectl on lab-upg-w1 is v$TO" kubectl_is lab-upg-w1
check "both nodes Ready and schedulable (uncordoned)" eventually 30 nodes_ready_schedulable
check "kubeadm, kubelet, kubectl on hold on lab-upg-cp" held lab-upg-cp
check "kubeadm, kubelet, kubectl on hold on lab-upg-w1" held lab-upg-w1
finish
