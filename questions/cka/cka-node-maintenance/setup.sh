#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
# Preferred affinity puts the replicas on $NODE (so the drain has work to do) without blocking the move.
k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $APP}
spec:
  replicas: 3
  selector: {matchLabels: {app: $APP}}
  template:
    metadata: {labels: {app: $APP}}
    spec:
      affinity:
        nodeAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:
          - weight: 100
            preference: {matchExpressions: [{key: kubernetes.io/hostname, operator: In, values: [$NODE]}]}
      containers: [{name: main, image: $IMG_BUSYBOX, command: [sleep, "86400"], volumeMounts: [{name: scratch, mountPath: /scratch}]}]
      volumes: [{name: scratch, emptyDir: {}}]
---
apiVersion: v1
kind: Pod
metadata: {name: $BARE}
spec:
  nodeName: $NODE
  containers: [{name: main, image: $IMG_BUSYBOX, command: [sleep, "86400"]}]
YAML
deploy_ready "$NS" "$APP" 120s
