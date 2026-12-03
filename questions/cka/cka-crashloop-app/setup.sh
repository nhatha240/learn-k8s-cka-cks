#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k -n "$NS" create configmap "$CM" --from-literal=mode="$MODE" --dry-run=client -o yaml | k apply -f - >/dev/null
KEY=mode CMD="" LPORT=80
case $FAULT in
  cm-key) KEY=app_mode ;;
  command) CMD='command: ["nginx-server", "-g", "daemon off;"]' ;;
  liveness-port) LPORT=8080 ;;
esac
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
      - name: web
        image: $IMG_NGINX
        $CMD
        ports: [{containerPort: 80}]
        env: [{name: APP_MODE, valueFrom: {configMapKeyRef: {name: $CM, key: $KEY}}}]
        livenessProbe: {httpGet: {path: /, port: $LPORT}, initialDelaySeconds: 3, periodSeconds: 3, failureThreshold: 2}
YAML
sleep 15
