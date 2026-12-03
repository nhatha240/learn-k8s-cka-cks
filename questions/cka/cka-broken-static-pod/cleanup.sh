#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node lab-main-cp "if test -f $BACKUP/kube-scheduler.yaml; then cp -a $BACKUP/kube-scheduler.yaml $MANIFEST; rm -rf ${BACKUP:?}; fi"
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
eventually 120 pods_ready kube-system component=kube-scheduler 5s || { echo "scheduler not ready after cleanup" >&2; exit 1; }
