#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k -n "$NS" set resources deploy "$APP" --requests=cpu=50m,memory=32Mi
k apply -n "$NS" -f - <<YAML
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata: {name: $APP}
spec:
  scaleTargetRef: {apiVersion: apps/v1, kind: Deployment, name: $APP}
  minReplicas: $MIN
  maxReplicas: $MAX
  metrics:
  - type: Resource
    resource: {name: cpu, target: {type: Utilization, averageUtilization: $CPU}}
  behavior:
    scaleDown: {stabilizationWindowSeconds: $STAB}
YAML
