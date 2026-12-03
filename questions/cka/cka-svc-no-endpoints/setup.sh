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
  selector: {matchLabels: {app: $APP, tier: backend}}
  template:
    metadata: {labels: {app: $APP, tier: backend}}
    spec:
      containers:
      - {name: echo, image: $IMG_ECHO, args: ["-listen=:5678", "-text=hello-from-$APP"], ports: [{name: http, containerPort: 5678}]}
YAML
SEL="app: $APP" TP=5678
case $FAULT in
  selector) SEL="app: $APP, tier: frontend" ;;
  target-port) TP=8080 ;;
  named-port) TP=web ;;
esac
k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: v1
kind: Service
metadata: {name: $APP}
spec:
  selector: {$SEL}
  ports: [{port: $PORT, targetPort: $TP}]
YAML
deploy_ready "$NS" "$APP" 120s
