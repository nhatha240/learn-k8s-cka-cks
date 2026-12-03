#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k apply -n "$NS" -f - <<YAML
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: $ROUTE}
spec:
  parentRefs: [{name: $GW}]
  hostnames: ["$HOST"]
  rules:
  - matches:
    - headers: [{name: $HDR, value: "$HVAL"}]
    - path: {type: PathPrefix, value: $PFX}
      headers: [{name: $HDR, value: "$HVAL"}]
    backendRefs: [{name: app-canary, port: $PORT}]
  - matches: [{path: {type: PathPrefix, value: $PFX}}]
    backendRefs: [{name: app-stable, port: $PORT}]
YAML
