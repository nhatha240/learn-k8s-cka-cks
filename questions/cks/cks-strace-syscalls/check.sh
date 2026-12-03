#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
answer_ok() { [[ $(tr -d '[:space:]' <"$OUT" 2>/dev/null) == "$TARGET" ]]; }
check "$OUT holds the path the process opens" answer_ok
check "pod $POD still runs" pod_running "$NS" "$POD"
finish
