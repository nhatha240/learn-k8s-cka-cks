#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
H=(hpa "$APP" -n "$NS")
check "HPA targets Deployment $APP" jp_eq "Deployment/$APP" "${H[@]}" -o jsonpath='{.spec.scaleTargetRef.kind}/{.spec.scaleTargetRef.name}'
check "min $MIN / max $MAX replicas" jp_eq "$MIN/$MAX" "${H[@]}" -o jsonpath='{.spec.minReplicas}/{.spec.maxReplicas}'
check "CPU utilization target $CPU%" jp_eq "cpu/Utilization/$CPU" "${H[@]}" \
  -o jsonpath='{.spec.metrics[0].resource.name}/{.spec.metrics[0].resource.target.type}/{.spec.metrics[0].resource.target.averageUtilization}'
check "scale-down stabilization ${STAB}s" jp_eq "$STAB" "${H[@]}" -o jsonpath='{.spec.behavior.scaleDown.stabilizationWindowSeconds}'
metrics_ok() { [[ "$(k get "${H[@]}" -o jsonpath='{.status.currentMetrics[0].resource.current.averageUtilization}')" =~ ^[0-9]+$ ]]; }
check "HPA reads CPU metrics (not <unknown>)" eventually 150 metrics_ok
check "Deployment scaled to at least $MIN replicas" eventually 60 bash -c "[[ \$(kubectl --context $LAB_CONTEXT -n $NS get deploy $APP -o jsonpath='{.status.readyReplicas}') -ge $MIN ]]"
finish
