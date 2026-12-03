#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
expected() {
  case $MODE in
    restarts) k get pods -n "$NS" -o jsonpath='{range .items[*]}{.status.containerStatuses[0].restartCount} {.metadata.name}{"\n"}{end}' | sort -rn | head -1 | awk '{print $2}' ;;
    logline)  local p; for p in $(k get pods -n "$NS" -o name); do grep -qF "$ERR" <<<"$(k logs -n "$NS" "$p" --tail=50 2>/dev/null)" && echo "${p#pod/}"; done ;;
    label)    k get pods -n "$NS" -l "team=$TEAM" -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' | sort ;;
  esac
}
answer_ok() { [[ -s $OUT ]] && [[ "$(sed -e 's/[[:space:]]*$//' -e '/^$/d' "$OUT")" == "$(expected)" ]]; }
check "$OUT exists" test -s "$OUT"
check "$OUT contains the right answer" answer_ok
finish
