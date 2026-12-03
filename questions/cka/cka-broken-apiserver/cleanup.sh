#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node lab-upg-cp "if test -f $BACKUP/kube-apiserver.yaml; then cp -a $BACKUP/kube-apiserver.yaml $MANIFEST; rm -rf ${BACKUP:?}; fi"
api_up() { [[ "$(k get --raw /readyz --request-timeout=5s 2>/dev/null)" == ok ]]; }
eventually 240 api_up || { echo "lab-upgrade API not back after cleanup" >&2; exit 1; }
