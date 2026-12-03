#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k label ns "$NSAPP" "$LKEY=granted" --overwrite
k apply -f - <<YAML
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: $ROUTE, namespace: $NSAPP}
spec:
  parentRefs: [{name: shared, namespace: $NSGW}]
  hostnames: ["$HOST"]
  rules:
  - backendRefs: [{name: api, namespace: $NSBACK, port: $PORT}]
---
apiVersion: gateway.networking.k8s.io/v1beta1
kind: ReferenceGrant
metadata: {name: allow-$NSAPP-routes, namespace: $NSBACK}
spec:
  from: [{group: gateway.networking.k8s.io, kind: HTTPRoute, namespace: $NSAPP}]
  to: [{group: "", kind: Service, name: api}]
YAML
