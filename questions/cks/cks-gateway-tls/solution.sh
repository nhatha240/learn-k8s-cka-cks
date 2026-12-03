#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k -n "$NS" create secret tls "$SECRET" --cert="$CERTDIR/tls.crt" --key="$CERTDIR/tls.key"
k apply -n "$NS" -f - <<YAML
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: $GW}
spec:
  gatewayClassName: cilium
  listeners:
  - name: https
    protocol: HTTPS
    port: 443
    hostname: $HOST
    tls: {mode: Terminate, certificateRefs: [{kind: Secret, name: $SECRET}]}
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: $ROUTE}
spec:
  parentRefs: [{name: $GW}]
  hostnames: [$HOST]
  rules: [{backendRefs: [{name: $APP, port: 80}]}]
YAML
