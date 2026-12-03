#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
sc_mode() { local s; s=$(k exec -n "$NS" "$1" -- grep '^Seccomp:' /proc/1/status 2>/dev/null); echo "${s##*[[:space:]]}"; }   # 0 none, 2 filter
installed() { on_node "$NODE" "cmp -s $SRC $DEST/$PROFILE"; }
running_on_node() { [[ $(k get pod "$POD" -n "$NS" -o jsonpath='{.status.phase}/{.spec.nodeName}') == "Running/$NODE" ]]; }
uses_profile() { [[ "$(k get pod "$POD" -n "$NS" -o jsonpath='{.spec.securityContext.seccompProfile.localhostProfile}{.spec.containers[0].securityContext.seccompProfile.localhostProfile}')" == "profiles/$PROFILE" ]]; }
blocked() {
  local out
  if [[ $MODE == mkdir ]]; then out=$(k exec -n "$NS" "$POD" -- mkdir /tmp/lab-probe 2>&1)
  else out=$(k exec -n "$NS" "$POD" -- chmod 777 /tmp 2>&1); fi
  grep -qi 'not permitted' <<<"$out"
}
dep_default() {
  local p; p=$(k get pods -n "$NS" -l "app=$DEP" --field-selector=status.phase=Running -o name | head -1)
  [[ -n $p ]] && [[ $(sc_mode "$p") == 2 ]] &&
  [[ "$(k get deploy "$DEP" -n "$NS" -o jsonpath='{.spec.template.spec.securityContext.seccompProfile.type}{.spec.template.spec.containers[0].securityContext.seccompProfile.type}')" == RuntimeDefault ]]
}
check "profile installed as $DEST/$PROFILE on $NODE" installed
check "Pod $POD is Running on $NODE" eventually 60 running_on_node
check "Pod $POD uses Localhost profile profiles/$PROFILE" uses_profile
filtered() { [[ $(sc_mode "$POD") == 2 ]]; }
check "container runs with a seccomp filter" filtered
check "$MODE is blocked by the profile" blocked
check "Deployment $DEP pods use RuntimeDefault" eventually 90 dep_default
finish
