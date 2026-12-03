#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
if [[ $LEVEL == baseline ]]; then extra_pod='hostPID: true'; extra_ctr='securityContext: {privileged: true}'
else extra_pod='hostPID: false'; extra_ctr='securityContext: {}'; fi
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
      $extra_pod
      containers:
      - name: app
        image: $IMG_ECHO
        args: ["-listen=:5678", "-text=$APP"]
        ports: [{containerPort: 5678}]
        $extra_ctr
---
apiVersion: v1
kind: Service
metadata: {name: $APP}
spec: {selector: {app: $APP}, ports: [{port: 80, targetPort: 5678}]}
YAML
deploy_ready "$NS" "$APP" 120s
