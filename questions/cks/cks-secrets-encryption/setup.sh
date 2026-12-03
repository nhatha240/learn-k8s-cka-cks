#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k create secret generic "$SEC" -n "$NS" --from-literal=value="plain-$LAB_SEED" --dry-run=client -o yaml | k apply -f - >/dev/null
on_node lab-main-cp "mkdir -p $BACKUP && { test -f $BACKUP/kube-apiserver.yaml || cp -a $MANIFEST $BACKUP/kube-apiserver.yaml; }"
