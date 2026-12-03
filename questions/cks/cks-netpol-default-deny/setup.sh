#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS" "$NS2"
k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $API}
spec:
  replicas: 1
  selector: {matchLabels: {app: $API}}
  template:
    metadata: {labels: {app: $API}}
    spec:
      containers: [{name: echo, image: $IMG_ECHO, args: ["-listen=:$PORT", "-text=$API"], ports: [{containerPort: $PORT}]}]
---
apiVersion: v1
kind: Service
metadata: {name: $API}
spec: {selector: {app: $API}, ports: [{port: $PORT, targetPort: $PORT}]}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: $FRONT}
spec:
  replicas: 1
  selector: {matchLabels: {app: $FRONT}}
  template:
    metadata: {labels: {app: $FRONT}}
    spec:
      containers: [{name: sh, image: $IMG_BUSYBOX, command: ["sleep", "infinity"]}]
YAML
k apply -n "$NS2" -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: web}
spec:
  replicas: 1
  selector: {matchLabels: {app: web}}
  template:
    metadata: {labels: {app: web}}
    spec:
      containers: [{name: echo, image: $IMG_ECHO, args: ["-listen=:5678", "-text=public"], ports: [{containerPort: 5678}]}]
---
apiVersion: v1
kind: Service
metadata: {name: web}
spec: {selector: {app: web}, ports: [{port: 80, targetPort: 5678}]}
YAML
deploy_ready "$NS" "$API" 120s; deploy_ready "$NS" "$FRONT" 120s; deploy_ready "$NS2" web 120s
