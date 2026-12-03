#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node lab-main-cp "if test -f $BACKUP/kube-apiserver.yaml; then cp -a $BACKUP/kube-apiserver.yaml $MANIFEST; rm -rf ${BACKUP:?}; fi"
api_up() { [[ $(k get --raw /readyz --request-timeout=5s 2>/dev/null) == ok ]] && ! grep -q -- '--audit-policy-file' <<<"$(pgrep -af '^kube-apiserver ')"; }
eventually 300 api_up || { echo "lab-main API not back after cleanup" >&2; exit 1; }
on_node lab-main-cp "rm -rf ${POLDIR:?} ${LOGDIR:?}"
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
