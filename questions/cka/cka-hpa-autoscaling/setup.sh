#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
# deliberately WITHOUT cpu requests: the HPA cannot compute utilization until they are added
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
      containers: [{name: app, image: $IMG_NGINX, ports: [{containerPort: 80}]}]
YAML
deploy_ready "$NS" "$APP" 120s
