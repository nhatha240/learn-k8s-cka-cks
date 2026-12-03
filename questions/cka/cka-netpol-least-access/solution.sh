#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
if [[ $MODE == ingress ]]; then
k apply -n "$NS" -f - <<YAML
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: $NP}
spec:
  podSelector: {matchLabels: {app: $API}}
  policyTypes: [Ingress]
  ingress:
  - from: [{podSelector: {matchLabels: {app: $CLIENT}}}]
    ports: [{protocol: TCP, port: $PORT}]
YAML
else
k apply -n "$NS" -f - <<YAML
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: $NP}
spec:
  podSelector: {matchLabels: {app: $CLIENT}}
  policyTypes: [Egress]
  egress:
  - to: [{podSelector: {matchLabels: {app: $API}}}]
    ports: [{protocol: TCP, port: $PORT}]
  - to: [{namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: kube-system}}}]
    ports: [{protocol: UDP, port: 53}, {protocol: TCP, port: 53}]
YAML
fi
