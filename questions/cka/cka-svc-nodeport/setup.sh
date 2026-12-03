#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $APP}
spec:
  replicas: 2
  selector: {matchLabels: {app: $APP}}
  template:
    metadata: {labels: {app: $APP}}
    spec:
      containers: [{name: echo, image: $IMG_ECHO, args: ["-listen=:5678", "-text=$APP-ok"], ports: [{name: web, containerPort: 5678}]}]
YAML
deploy_ready "$NS" "$APP" 120s
