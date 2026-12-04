#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
arg() { grep -oE -- "--$1=[^ ]+" <<<"$(pgrep -af '^kube-apiserver ')" | head -1 | cut -d= -f2-; }
api_up() { [[ $(k get --raw /readyz --request-timeout=5s 2>/dev/null) == ok ]]; }
authz_ok() { [[ $(arg authorization-mode) == Node,RBAC ]]; }
nr_on() { [[ ,$(arg enable-admission-plugins), == *,NodeRestriction,* ]]; }
prof_off() { [[ $(arg profiling) == false ]]; }
# server-side dry-run: goes through admission (NodeRestriction) but never changes the node
node_cannot_touch_other() { ! on_node lab-main-w1 "kubectl --kubeconfig /etc/kubernetes/kubelet.conf label node lab-main-w2 lab-nr-probe=$LAB_SEED --overwrite --dry-run=server"; }
check "API server is healthy" eventually 240 api_up
check "--authorization-mode=Node,RBAC" eventually 60 authz_ok
check "NodeRestriction admission plugin is enabled" nr_on
check "--profiling=false" prof_off
check "a plain ServiceAccount cannot read secrets in kube-system" cannot_i get secrets -n kube-system --as=system:serviceaccount:default:default
check "kubelet of lab-main-w1 cannot label node lab-main-w2" node_cannot_touch_other
finish
