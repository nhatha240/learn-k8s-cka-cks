#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
for pair in "$S1:$PORT1" "$S2:$PORT2"; do
  n=${pair%%:*} p=${pair##*:}
  k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $n}
spec:
  replicas: 1
  selector: {matchLabels: {app: $n}}
  template:
    metadata: {labels: {app: $n}}
    spec:
      containers: [{name: echo, image: $IMG_ECHO, args: ["-listen=:5678", "-text=served-by-$n"], ports: [{containerPort: 5678}]}]
---
apiVersion: v1
kind: Service
metadata: {name: $n}
spec: {selector: {app: $n}, ports: [{port: $p, targetPort: 5678}]}
YAML
  deploy_ready "$NS" "$n" 120s
done
