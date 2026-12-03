#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
D=(deploy "$APP" -n "$NS")
check "Deployment $APP has 1 Ready replica" deploy_ready "$NS" "$APP" 120s
check "replicas still 1" jp_eq 1 "${D[@]}" -o jsonpath='{.spec.replicas}'
check "memory request still $MEM" jp_eq "$MEM" "${D[@]}" -o jsonpath='{.spec.template.spec.containers[0].resources.requests.memory}'
check "no nodeName used" jp_eq "" "${D[@]}" -o jsonpath='{.spec.template.spec.nodeName}'
if [[ $FAULT == pvc-class ]]; then
  check "the Pod still mounts a PVC at /data" jp_eq /data "${D[@]}" -o jsonpath='{.spec.template.spec.containers[0].volumeMounts[0].mountPath}'
fi
finish
