#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node lab-main-cp "if test -f $BACKUP/kube-apiserver.yaml; then cp -a $BACKUP/kube-apiserver.yaml $MANIFEST; rm -rf ${BACKUP:?}; fi"
api_up() { local a; a=$(pgrep -af '^kube-apiserver '); [[ $(k get --raw /readyz --request-timeout=5s 2>/dev/null) == ok ]] && ! grep -q AlwaysAllow <<<"$a" && grep -q NodeRestriction <<<"$a"; }
eventually 300 api_up || { echo "lab-main API not back after cleanup" >&2; exit 1; }
k label node lab-main-w2 lab-nr-probe- >/dev/null 2>&1 || true
