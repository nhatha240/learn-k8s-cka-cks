#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
k delete pv "$PV" --ignore-not-found >/dev/null
for n in $(cluster_nodes_of lab-main); do on_node "$n" "rm -rf ${HOSTDIR:?}"; done
