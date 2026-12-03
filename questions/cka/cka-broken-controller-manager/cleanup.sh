#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node lab-main-cp "if test -f $BACKUP/kcm.yaml; then cp -a $BACKUP/kcm.yaml $MANIFEST; rm -rf ${BACKUP:?}; fi"
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
eventually 150 pods_ready kube-system component=kube-controller-manager 5s || { echo "kcm not ready after cleanup" >&2; exit 1; }
