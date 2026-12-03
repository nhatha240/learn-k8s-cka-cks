#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
read -r o1 o2 <<<"$OLD"
declare_img() { case $1 in web) echo "${!o1}" ;; proxy) echo "$IMG_NGINX" ;; cache) echo "${!o2}" ;; toolbox) echo "$IMG_BUSYBOX" ;; fetcher) echo "$IMG_CURL" ;; esac; }
vulnerable() {   # ground truth from the same scanner and DB the candidate uses
  local n; n=$(trivy image -q --severity "$SEV" --format json "$1" 2>/dev/null | jq '[.Results[]?.Vulnerabilities[]?] | length')
  [[ ${n:-0} -gt 0 ]]
}
for d in web proxy cache toolbox fetcher; do
  i=$(declare_img "$d")
  if vulnerable "$i"; then check "$d ($i) has $SEV findings and was deleted" missing deploy "$d" -n "$NS"
  else check "$d ($i) has no $SEV findings and was kept" exists deploy "$d" -n "$NS"; fi
done
finish
