#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $DB}
spec:
  replicas: 1
  selector: {matchLabels: {app: $DB}}
  template:
    metadata: {labels: {app: $DB}}
    spec:
      containers: [{name: db, image: $IMG_ECHO, args: ["-listen=:$PORT", "-text=$DB"], ports: [{containerPort: $PORT}]}]
---
apiVersion: v1
kind: Service
metadata: {name: $DB}
spec: {selector: {app: $DB}, ports: [{port: $PORT, targetPort: $PORT}]}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: default-deny}
spec: {podSelector: {}, policyTypes: [Ingress, Egress]}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: allow-dns}
spec:
  podSelector: {}
  policyTypes: [Egress]
  egress:
  - to: [{namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: kube-system}}}]
    ports: [{protocol: UDP, port: 53}, {protocol: TCP, port: 53}]
YAML
deploy_ready "$NS" "$DB" 120s
