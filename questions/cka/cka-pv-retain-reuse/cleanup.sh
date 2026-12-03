#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k delete ns "$NSOLD" "$NSNEW" --ignore-not-found --wait=true >/dev/null
k delete pv "$PV" --ignore-not-found >/dev/null
on_node "$NODE" "rm -rf ${DIR:?}"
