#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
for n in app-stable app-canary; do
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
      containers: [{name: echo, image: $IMG_ECHO, args: ["-listen=:5678", "-text=$n"], ports: [{containerPort: 5678}]}]
---
apiVersion: v1
kind: Service
metadata: {name: $n}
spec: {selector: {app: $n}, ports: [{port: $PORT, targetPort: 5678}]}
YAML
done
k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: $GW}
spec:
  gatewayClassName: cilium
  listeners: [{name: http, protocol: HTTP, port: 80, allowedRoutes: {namespaces: {from: Same}}}]
YAML
deploy_ready "$NS" app-stable 120s; deploy_ready "$NS" app-canary 120s
