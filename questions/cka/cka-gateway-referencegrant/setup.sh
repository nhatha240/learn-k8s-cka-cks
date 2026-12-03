#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NSGW" "$NSAPP" "$NSBACK"
k apply -f - >/dev/null <<YAML
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: shared, namespace: $NSGW}
spec:
  gatewayClassName: cilium
  listeners:
  - name: http
    protocol: HTTP
    port: 80
    allowedRoutes:
      namespaces:
        from: Selector
        selector: {matchLabels: {$LKEY: granted}}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: api, namespace: $NSBACK}
spec:
  replicas: 1
  selector: {matchLabels: {app: api}}
  template:
    metadata: {labels: {app: api}}
    spec:
      containers: [{name: echo, image: $IMG_ECHO, args: ["-listen=:5678", "-text=api-$W"], ports: [{containerPort: 5678}]}]
---
apiVersion: v1
kind: Service
metadata: {name: api, namespace: $NSBACK}
spec: {selector: {app: api}, ports: [{port: $PORT, targetPort: 5678}]}
YAML
deploy_ready "$NSBACK" api 120s
