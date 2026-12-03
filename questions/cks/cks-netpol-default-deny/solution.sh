#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k apply -n "$NS" -f - <<YAML
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: $DENY}
spec:
  podSelector: {}
  policyTypes: [Ingress, Egress]
  egress:
  - to: [{namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: kube-system}}}]
    ports: [{protocol: UDP, port: 53}, {protocol: TCP, port: 53}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: $ALLOW}
spec:
  podSelector: {matchLabels: {app: $API}}
  policyTypes: [Ingress]
  ingress:
  - from: [{podSelector: {matchLabels: {app: $FRONT}}}]
    ports: [{protocol: TCP, port: $PORT}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: $ALLOW-egress}
spec:
  podSelector: {matchLabels: {app: $FRONT}}
  policyTypes: [Egress]
  egress:
  - to: [{podSelector: {matchLabels: {app: $API}}}]
    ports: [{protocol: TCP, port: $PORT}]
YAML
