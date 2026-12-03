#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
answer_ok() { [[ $(tr -d '[:space:]' <"$OUT" 2>/dev/null) == "$BAD" ]]; }
check "$OUT names the Deployment" answer_ok
for dname in cart catalog reviews search; do
  if [[ $dname == "$BAD" ]]; then check "$dname scaled to 0" jp_eq 0 deploy "$dname" -n "$NS" -o jsonpath='{.spec.replicas}'
  else check "$dname still runs" jp_eq 1 deploy "$dname" -n "$NS" -o jsonpath='{.status.readyReplicas}'; fi
done
finish
