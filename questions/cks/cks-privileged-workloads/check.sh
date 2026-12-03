#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
names=(ledger metrics-proxy node-agent report-gen sidecar-injector)
bad=$(for i in 0 1 2 3 4; do [[ $i == $((LAB_SEED % 5)) || $i == $(((LAB_SEED + 2) % 5)) ]] && echo "${names[$i]}"; done | sort)
answer_ok() { [[ "$(sed -e 's/[[:space:]]*$//' -e '/^$/d' "$OUT")" == "$bad" ]]; }
check "$OUT lists the dangerous Deployments" answer_ok
for n in "${names[@]}"; do
  if grep -qx "$n" <<<"$bad"; then check "$n scaled to 0" jp_eq 0 deploy "$n" -n "$NS" -o jsonpath='{.spec.replicas}'
  else check "$n still runs" jp_eq 1 deploy "$n" -n "$NS" -o jsonpath='{.status.readyReplicas}'; fi
done
finish
