#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
sudo rm -rf "${CERTDIR:?}"; sudo mkdir -p "$CERTDIR" && sudo chown ubuntu:ubuntu "$CERTDIR"
openssl req -x509 -nodes -newkey rsa:2048 -days 30 -subj "/CN=$HOST" -addext "subjectAltName=DNS:$HOST" \
  -keyout "$CERTDIR/tls.key" -out "$CERTDIR/tls.crt" 2>/dev/null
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
      containers: [{name: echo, image: $IMG_ECHO, args: ["-listen=:5678", "-text=secure-$APP"], ports: [{containerPort: 5678}]}]
---
apiVersion: v1
kind: Service
metadata: {name: $APP}
spec: {selector: {app: $APP}, ports: [{port: 80, targetPort: 5678}]}
YAML
deploy_ready "$NS" "$APP" 120s
