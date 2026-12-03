#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
check "unmanaged Pod $BARE was removed" missing pod "$BARE" -n "$NS"
check "Deployment $APP has 3 Ready replicas" deploy_ready "$NS" "$APP" 90s
check "no $APP replica runs on $NODE" jp_eq "" pods -n "$NS" -l "app=$APP" -o jsonpath="{.items[?(@.spec.nodeName==\"$NODE\")].metadata.name}"
check "$NODE is schedulable again" jp_eq "" node "$NODE" -o jsonpath='{.spec.unschedulable}'
check "DaemonSet Pods on $NODE are still running" jp_match 'cilium' pods -n kube-system --field-selector "spec.nodeName=$NODE" -o jsonpath='{.items[*].metadata.name}'
finish
