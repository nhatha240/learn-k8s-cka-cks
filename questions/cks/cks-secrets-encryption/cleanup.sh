#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
api_up() { [[ $(k get --raw /readyz --request-timeout=5s 2>/dev/null) == ok ]]; }
uses_enc() { grep -q -- '--encryption-provider-config' <<<"$(pgrep -af '^kube-apiserver ')"; }
if uses_enc && on_node lab-main-cp "test -f $ENC"; then
  # 1. make identity the WRITE provider (keep the other providers for reading), restart the API server
  # shellcheck disable=SC2016  # awk program
  on_node lab-main-cp 'awk '"'"'p && /^[[:space:]]*-/ { match($0, /^[[:space:]]*/); print substr($0, 1, RLENGTH) "- identity: {}"; p=0 } { print } /^[[:space:]]*providers:[[:space:]]*$/ { p=1 }'"'"' '"$ENC"' >/tmp/enc-cleanup.yaml && cp /tmp/enc-cleanup.yaml '"$ENC"' && rm /tmp/enc-cleanup.yaml'
  on_node lab-main-cp "crictl stop \$(crictl ps -q --name kube-apiserver) >/dev/null 2>&1; true"
  sleep 15; eventually 300 api_up || { echo "API not back (decrypt step)" >&2; exit 1; }
  # 2. rewrite every secret in the cluster as plain data
  for ns in $(k get ns -o jsonpath='{.items[*].metadata.name}'); do
    k get secrets -n "$ns" -o json | k replace -f - >/dev/null 2>&1 || true
  done
fi
# 3. original manifest back, config gone
on_node lab-main-cp "if test -f $BACKUP/kube-apiserver.yaml; then cp -a $BACKUP/kube-apiserver.yaml $MANIFEST; rm -rf ${BACKUP:?}; fi"
gone() { api_up && ! uses_enc; }
eventually 300 gone || { echo "lab-main API not back after cleanup" >&2; exit 1; }
on_node lab-main-cp "rm -rf ${ENCDIR:?}"
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
