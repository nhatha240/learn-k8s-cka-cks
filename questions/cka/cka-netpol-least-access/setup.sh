#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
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
      containers:
      - {name: echo, image: $IMG_ECHO, args: ["-listen=:$PORT", "-text=$API"], ports: [{containerPort: $PORT}]}
---
apiVersion: v1
kind: Service
metadata: {name: $API}
spec: {selector: {app: $API}, ports: [{port: $PORT, targetPort: $PORT}]}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: $DECOY}
spec:
  replicas: 1
  selector: {matchLabels: {app: $DECOY}}
  template:
    metadata: {labels: {app: $DECOY}}
    spec:
      containers:
      - {name: echo, image: $IMG_ECHO, args: ["-listen=:9100", "-text=$DECOY"], ports: [{containerPort: 9100}]}
---
apiVersion: v1
kind: Service
metadata: {name: $DECOY}
spec: {selector: {app: $DECOY}, ports: [{port: 9100, targetPort: 9100}]}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: $CLIENT}
spec:
  replicas: 1
  selector: {matchLabels: {app: $CLIENT}}
  template:
    metadata: {labels: {app: $CLIENT}}
    spec:
      containers:
      - {name: sh, image: $IMG_BUSYBOX, command: ["sleep", "infinity"]}
YAML
deploy_ready "$NS" "$API" 120s; deploy_ready "$NS" "$DECOY" 120s; deploy_ready "$NS" "$CLIENT" 120s
