#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node "$NODE" "if test -f $BACKUP/config.yaml; then cp -a $BACKUP/config.yaml $CFG; rm -rf ${BACKUP:?}; fi; systemctl restart kubelet"
eventually 120 node_ready "$NODE" || { echo "node $NODE not Ready after cleanup" >&2; exit 1; }
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
