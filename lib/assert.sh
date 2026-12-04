# shellcheck shell=bash
# Grading helpers for check.sh. Grade BEHAVIOUR, never diff YAML.
#   check "description" <command...>   one scored sub-check
#   finish                              prints SCORE x/y; exit 0 only if all passed
#
# No free points: LAB_BASELINE (set by the host when grading) lists the sub-checks that already passed right after
# setup, before the candidate did anything ("image unchanged", "other pods not affected", ...). Those count only
# once every other sub-check passes, so an untouched task scores 0 while a fully solved one scores 100%.

_LAB_PASS=0 _LAB_TOTAL=0 _LAB_GPASS=0 _LAB_GTOTAL=0

_lab_is_baseline() { [[ -n ${LAB_BASELINE:-} ]] && grep -qxF -- "$1" <<<"$LAB_BASELINE"; }

check() {
  local desc=$1 ok=0; shift
  "$@" >/dev/null 2>&1 && ok=1
  if _lab_is_baseline "$desc"; then
    _LAB_GTOTAL=$((_LAB_GTOTAL + 1)); _LAB_GPASS=$((_LAB_GPASS + ok))
  else
    _LAB_TOTAL=$((_LAB_TOTAL + 1)); _LAB_PASS=$((_LAB_PASS + ok))
  fi
  if (( ok )); then echo "  ✓ $desc"; else echo "  ✗ $desc"; fi
}

finish() {
  local pass=$_LAB_PASS total=$((_LAB_TOTAL + _LAB_GTOTAL))
  if (( _LAB_PASS == _LAB_TOTAL )); then pass=$((pass + _LAB_GPASS))
  elif (( _LAB_GPASS > 0 )); then echo "  ($_LAB_GPASS check(s) that already held before you started count only once the task is solved)"; fi
  echo "SCORE $pass/$total"
  [[ $pass -eq $total && $total -gt 0 ]]
}

# ---------- predicates (return 0/1, quiet) ----------
exists()        { k get "$@" >/dev/null 2>&1; }                     # exists <kind> <name> [-n ns]
missing()       { ! k get "$@" >/dev/null 2>&1; }
jp()            { k get "$@" 2>/dev/null; }                          # jp <kind> <name> -n ns -o jsonpath=...
jp_eq()         { local want=$1; shift; [[ "$(k get "$@" 2>/dev/null)" == "$want" ]]; }   # jp_eq <value> <get args>
jp_match()      { local re=$1; shift; [[ "$(k get "$@" 2>/dev/null)" =~ $re ]]; }
pod_running()   { [[ "$(k get pod "$2" -n "$1" -o jsonpath='{.status.phase}' 2>/dev/null)" == Running ]]; }
# LAB_WAIT_MAX (seconds, set by `lab grade`): cap every wait. When a candidate submits, the cluster has settled, so a
# failing criterion should fail fast instead of waiting its full window. Selftest leaves it unset (full windows).
wait_cap() { local t=${1%s}; [[ -n ${LAB_WAIT_MAX:-} ]] && (( t > LAB_WAIT_MAX )) && t=$LAB_WAIT_MAX; echo "$t"; }
pods_ready()    { k wait -n "$1" --for=condition=Ready pod -l "$2" --timeout="$(wait_cap "${3:-60s}")s" >/dev/null 2>&1; }   # pods_ready ns selector
deploy_ready()  { k rollout status -n "$1" deploy/"$2" --timeout="$(wait_cap "${3:-90s}")s" >/dev/null 2>&1; }
node_ready()    { [[ "$(k get node "$1" -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)" == True ]]; }
can_i()         { [[ "$(k auth can-i "$@" 2>/dev/null)" == yes ]]; }  # can_i get pods --as=system:serviceaccount:ns:sa -n ns
cannot_i()      { [[ "$(k auth can-i "$@" 2>/dev/null)" == no ]]; }
file_has()      { on_node "$1" "grep -qE -- $(printf '%q' "$3") $(printf '%q' "$2")"; }   # file_has <node> <path> <regex>
file_exists()   { on_node "$1" "test -s $(printf '%q' "$2")"; }

# Probe pod: run a short-lived curl pod with given labels in a namespace.
#   http_code_from <ns> <labels k=v,..> <url>  -> prints HTTP code ("000" on failure)
http_code_from() {
  local ns=$1 labels=$2 url=$3 name
  name="probe-$(date +%s%N | tail -c 7)"
  k run "$name" -n "$ns" --labels="$labels,lab-probe=true" --image="$IMG_CURL" --restart=Never --rm -i --quiet \
    --command -- curl -s -o /dev/null -m 5 -w '%{http_code}' "$url" 2>/dev/null | tail -c 3
}
# reachable = any HTTP answer (even 4xx); unreachable = connection failed/timed out
reachable_from()   { local c; c=$(http_code_from "$@"); [[ $c =~ ^[1-5][0-9][0-9]$ ]]; }
unreachable_from() { ! reachable_from "$@"; }

# HTTP from the CP node itself (works for ClusterIP with Cilium KPR / kube-proxy). Extra curl args allowed.
http_body()  { curl -s -m 5 "$@" 2>/dev/null; }
http_code()  { curl -s -o /dev/null -m 5 -w '%{http_code}' "$@" 2>/dev/null; }

# Wait until a command succeeds (for eventually-consistent checks).
eventually() {   # eventually <seconds> <command...>
  local t; t=$(wait_cap "$1"); shift; local end=$(( $(date +%s) + t ))
  until "$@" >/dev/null 2>&1; do (( $(date +%s) < end )) || return 1; sleep 2; done
}

# Host-header HTTP helpers for Ingress / Gateway checks (curl from the CP node).
#   body_is <want> <curl args...>   code_is <want> <curl args...>
body_is() { local want=$1; shift; [[ "$(curl -s -m 5 "$@" 2>/dev/null)" == "$want" ]]; }
code_is() { local want=$1; shift; [[ "$(curl -s -o /dev/null -w '%{http_code}' -m 5 "$@" 2>/dev/null)" == "$want" ]]; }
not() { ! "$@"; }   # check "x is NOT true" not <predicate...>
