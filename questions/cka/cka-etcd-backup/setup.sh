#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node lab-main-cp "mkdir -p /opt/etcd-backups && rm -f ${SNAP:?}"
k -n "$CMNS" create configmap backup-marker --from-literal=id="$MARK" --dry-run=client -o yaml | k apply -f - >/dev/null
