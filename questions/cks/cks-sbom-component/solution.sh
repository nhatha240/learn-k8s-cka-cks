#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
img() { k get deploy "$1" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].image}'; }
trivy image -q --format "$FORMAT" --output "$SBOM" "$(img "$TARGET")"
for d in frontend fetcher legacy; do
  if trivy image -q --format cyclonedx "$(img "$d")" | jq -e --arg p "$PKG" 'any(.components[]?; .name==$p)' >/dev/null; then
    echo "$d" >"$OUT"; k delete deploy "$d" -n "$NS"; break
  fi
done
