#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
for d in $(k get deploy -n "$NS" -o jsonpath='{.items[*].metadata.name}'); do
  i=$(k get deploy "$d" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].image}')
  n=$(trivy image -q --severity "$SEV" --format json "$i" | jq '[.Results[]?.Vulnerabilities[]?] | length')
  [[ ${n:-0} -gt 0 ]] && k delete deploy "$d" -n "$NS"
done
true
