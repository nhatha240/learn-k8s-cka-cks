#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k delete runtimeclass "$RC" --ignore-not-found >/dev/null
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
      containers: [{name: main, image: $IMG_BUSYBOX, command: ["sleep", "infinity"]}]
YAML
deploy_ready "$NS" "$APP" 120s
