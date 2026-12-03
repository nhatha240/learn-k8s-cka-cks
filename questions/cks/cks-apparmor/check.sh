#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
loaded() { on_node "$NODE" "grep -qx '$PROFILE (enforce)' /sys/kernel/security/apparmor/profiles"; }
on_node_ok() { [[ $(k get pod "$POD" -n "$NS" -o jsonpath='{.spec.nodeName}') == "$NODE" ]]; }
confined() { [[ $(k exec -n "$NS" "$POD" -- cat /proc/1/attr/current 2>/dev/null) == "$PROFILE (enforce)" ]]; }
denied() {
  if [[ $MODE == write ]]; then ! k exec -n "$NS" "$POD" -- touch /tmp/lab-probe
  else ! k exec -n "$NS" "$POD" -- wget -q -T 3 -O /dev/null http://kubernetes.default.svc:443; fi
}
check "profile $PROFILE is loaded in enforce mode on $NODE" loaded
check "Pod $POD is Running" eventually 60 pod_running "$NS" "$POD"
check "Pod $POD runs on $NODE" on_node_ok
check "container process is confined by $PROFILE" confined
check "the profile denies the action ($MODE)" denied
finish
