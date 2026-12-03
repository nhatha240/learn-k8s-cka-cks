#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k create secret generic "$SECRET" -n "$NS" --from-literal="$KEY=S3cr3t-$LAB_SEED-$NSW" --dry-run=client -o yaml | k apply -f - >/dev/null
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
        command: ["sleep", "infinity"]
        env:
        - name: $ENVN
          valueFrom: {secretKeyRef: {name: $SECRET, key: $KEY}}
YAML
deploy_ready "$NS" "$APP" 120s
