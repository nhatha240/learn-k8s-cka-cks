#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
check "kube-controller-manager is Running and Ready" eventually 120 pods_ready kube-system component=kube-controller-manager 5s
check "controller-manager stays up (20s)" on_node lab-main-cp \
  "[ \$(crictl ps --name '^kube-controller-manager\$' --state running -q | wc -l) = 1 ] && sleep 20 && [ \$(crictl ps --name '^kube-controller-manager\$' --state running -q | wc -l) = 1 ]"
check "Deployment $APP has 2 Ready replicas" deploy_ready "$NS" "$APP" 120s
rs_owned() { [[ "$(k -n "$NS" get rs -o jsonpath='{range .items[*]}{.metadata.ownerReferences[0].kind}{"\n"}{end}' | sort -u)" == Deployment ]]; }
check "ReplicaSets are owned by the Deployment (not created by hand)" rs_owned
finish
