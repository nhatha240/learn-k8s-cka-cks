#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
h=$(_lab_hash pcvalues)
k apply -f - >/dev/null <<YAML
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata: {name: batch-low, labels: {lab-question: $LAB_QID}}
value: $(( 100 + h % 900 ))
---
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata: {name: ops-elevated, labels: {lab-question: $LAB_QID}}
value: $(( 500000 + h % 400000 ))
description: existing user-defined class
YAML
k -n "$NS" create deploy "$APP" --image="$IMG_NGINX" --replicas=2 --dry-run=client -o yaml | k apply -f - >/dev/null
deploy_ready "$NS" "$APP" 120s
