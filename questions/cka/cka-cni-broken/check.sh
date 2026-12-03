#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
calico_ready_on_node() {
  [[ "$(k -n kube-system get pods -l k8s-app=calico-node --field-selector "spec.nodeName=$NODE" \
        -o jsonpath='{.items[0].status.containerStatuses[0].ready}')" == true ]]
}
check "calico-node on $NODE is Ready" eventually 120 calico_ready_on_node
ds_available() {
  local a d
  read -r a d <<<"$(k -n kube-system get ds calico-node -o jsonpath='{.status.numberAvailable} {.status.desiredNumberScheduled}')"
  [[ -n $a && $a == "$d" ]]
}
check "calico-node DaemonSet fully available" eventually 120 ds_available
check "CNI config present on $NODE" on_node "$NODE" "ls /etc/cni/net.d/*calico*.conflist"
check "Pod $POD runs on $NODE" eventually 90 jp_eq "Running/$NODE" pod "$POD" -n default -o jsonpath='{.status.phase}/{.spec.nodeName}'
check "Pod $POD has a Pod IP from the Calico pool" jp_match '^172\.20\.' pod "$POD" -n default -o jsonpath='{.status.podIP}'
finish
