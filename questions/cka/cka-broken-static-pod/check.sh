#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
check "kube-scheduler static pod manifest exists" on_node lab-main-cp "test -s $MANIFEST"
check "kube-scheduler is Running and Ready" eventually 90 pods_ready kube-system component=kube-scheduler 5s
check "scheduler stays healthy (no restarts in the last 20s)" eventually 60 on_node lab-main-cp \
  "[ \$(crictl ps --name '^kube-scheduler\$' --state running -q | wc -l) = 1 ] && sleep 20 && [ \$(crictl ps --name '^kube-scheduler\$' --state running -q | wc -l) = 1 ]"
check "Deployment $APP has all replicas Ready" deploy_ready "$NS" "$APP" 90s
check "Deployment does not bypass the scheduler with nodeName" jp_eq "" deploy "$APP" -n "$NS" -o jsonpath='{.spec.template.spec.nodeName}'
finish
