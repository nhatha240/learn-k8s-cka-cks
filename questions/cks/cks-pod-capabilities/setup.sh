#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $APP}
spec:
  replicas: 1
  selector: {matchLabels: {app: $APP}}
  template:
    metadata: {labels: {app: $APP}}
    spec:
      containers:
      - name: web
        image: $IMG_BUSYBOX
        command: ["sh", "-c", "mkdir -p /tmp/www && echo $APP > /tmp/www/index.html && exec httpd -f -p $PORT -h /tmp/www"]
        ports: [{containerPort: $PORT}]
---
apiVersion: v1
kind: Service
metadata: {name: $APP}
spec: {selector: {app: $APP}, ports: [{port: 80, targetPort: $PORT}]}
YAML
deploy_ready "$NS" "$APP" 120s
