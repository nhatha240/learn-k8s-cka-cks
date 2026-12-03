#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
sandboxed() {   # every running pod reports the gVisor kernel in dmesg
  local p n=0
  for p in $(k get pods -n "$NS" -l "app=$APP" --field-selector=status.phase=Running -o name); do
    grep -qi gvisor <<<"$(k exec -n "$NS" "$p" -- dmesg 2>/dev/null)" || return 1; n=$((n+1))
  done
  (( n >= 2 ))
}
check "RuntimeClass $RC uses handler runsc" jp_eq runsc runtimeclass "$RC" -o jsonpath='{.handler}'
check "Deployment $APP uses runtimeClassName $RC" jp_eq "$RC" deploy "$APP" -n "$NS" -o jsonpath='{.spec.template.spec.runtimeClassName}'
check "Deployment $APP is fully ready" deploy_ready "$NS" "$APP" 120s
check "every pod of $APP runs inside gVisor" eventually 60 sandboxed
finish
