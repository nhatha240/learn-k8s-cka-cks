#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NSDB" "$NSAPP" "$NSOTHER"
k label ns "$NSAPP" "team=$TEAM" --overwrite >/dev/null
k apply -n "$NSDB" -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: db}
spec:
  replicas: 1
  selector: {matchLabels: {app: db}}
  template:
    metadata: {labels: {app: db}}
    spec:
      containers: [{name: db, image: $IMG_ECHO, args: ["-listen=:$PORT", "-text=db"], ports: [{containerPort: $PORT}]}]
---
apiVersion: v1
kind: Service
metadata: {name: db}
spec: {selector: {app: db}, ports: [{port: $PORT, targetPort: $PORT}]}
YAML
deploy_ready "$NSDB" db 120s
