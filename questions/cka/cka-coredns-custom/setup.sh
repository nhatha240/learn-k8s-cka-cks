#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
mkdir -p "$BACKUP"
[[ -f $BACKUP/cm.json ]] || k -n kube-system get cm coredns -o json | jq '{data: .data}' >"$BACKUP/cm.json"
k -n "$NS" create deploy backend --image="$IMG_ECHO" --dry-run=client -o yaml -- /http-echo -listen=:5678 -text=backend-ok | k apply -f - >/dev/null
k -n "$NS" expose deploy backend --port=8080 --target-port=5678 --dry-run=client -o yaml | k apply -f - >/dev/null
deploy_ready "$NS" backend 120s
