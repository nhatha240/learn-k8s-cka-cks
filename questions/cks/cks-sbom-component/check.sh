#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
img_of() { case $1 in frontend) echo "$IMG_NGINX" ;; fetcher) echo "$IMG_CURL" ;; legacy) echo "$IMG_OLD_HTTPD" ;; esac; }
has_pkg() { trivy image -q --format cyclonedx "$(img_of "$1")" 2>/dev/null | jq -e --arg p "$PKG" 'any(.components[]?; .name==$p)' >/dev/null; }
owner=""; for d in frontend fetcher legacy; do has_pkg "$d" && owner=$d; done
sbom_ok() {
  local repo; repo=$(img_of "$TARGET"); repo=${repo%:*}
  if [[ $FORMAT == spdx-json ]]; then jq -e --arg r "$repo" '(.spdxVersion | startswith("SPDX-")) and (.name | contains($r)) and (.packages | length > 3)' "$SBOM" >/dev/null
  else jq -e --arg r "$repo" '.bomFormat=="CycloneDX" and (.metadata.component.name | contains($r)) and (.components | length > 3)' "$SBOM" >/dev/null; fi
}
answer_ok() { [[ -n $owner && $(tr -d '[:space:]' <"$OUT" 2>/dev/null) == "$owner" ]]; }
check "$SBOM is a $FORMAT SBOM of $TARGET's image" sbom_ok
check "$OUT names the Deployment whose image contains $PKG" answer_ok
for d in frontend fetcher legacy; do
  if [[ $d == "$owner" ]]; then check "$d was deleted" missing deploy "$d" -n "$NS"
  else check "$d was kept" exists deploy "$d" -n "$NS"; fi
done
finish
