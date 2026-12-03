#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
on_node lab-main-cp "mkdir -p $BACKUP && { test -f $BACKUP/kube-apiserver.yaml || cp -a $MANIFEST $BACKUP/kube-apiserver.yaml; }"
