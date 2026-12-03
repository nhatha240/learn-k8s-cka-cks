#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node lab-main-cp "rm -f ${SNAP:?}"
k -n "$CMNS" delete configmap backup-marker --ignore-not-found >/dev/null
