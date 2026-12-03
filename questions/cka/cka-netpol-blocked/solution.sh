#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k apply -n "$NS" -f - <<YAML
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: $NP}
spec:
  podSelector: {}
  policyTypes: [Ingress, Egress]
  ingress:
  - from: [{podSelector: {matchLabels: {app: $WEB}}}]
    ports: [{protocol: TCP, port: $PORT}]
  egress:
  - to: [{podSelector: {matchLabels: {app: $DB}}}]
    ports: [{protocol: TCP, port: $PORT}]
YAML
