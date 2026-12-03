#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
answer_ok() { [[ $(tr -d '[:space:]' <"$OUT" 2>/dev/null) == "$NS/$BAD" ]]; }
check "$OUT names $NS/<pod>" answer_ok
check "the miner pod was deleted" missing pod "$BAD" -n "$NS"
for p in worker-a worker-b worker-c worker-d; do
  [[ $p == "$BAD" ]] && continue
  check "pod $p was kept" pod_running "$NS" "$p"
done
finish
