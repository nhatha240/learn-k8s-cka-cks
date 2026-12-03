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
      containers:
      - name: app
        image: $IMG_BUSYBOX
        command: ["sh", "-c", "mkdir -p $DIR && while true; do date > $DIR/heartbeat || exit 1; sleep 3; done"]
        readinessProbe:
          exec: {command: ["sh", "-c", "test \$(( \$(date +%s) - \$(date -r $DIR/heartbeat +%s) )) -lt 10"]}
          periodSeconds: 5
YAML
deploy_ready "$NS" "$APP" 120s
