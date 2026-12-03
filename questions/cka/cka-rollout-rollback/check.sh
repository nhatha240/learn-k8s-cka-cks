#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
D=(deploy "$APP" -n "$NS")
if [[ $REV == 2 ]]; then want=$IMG_REV2; else want=$IMG_REV3; fi
check "Deployment runs the image of revision $REV ($want)" jp_eq "$want" "${D[@]}" -o jsonpath='{.spec.template.spec.containers[0].image}'
check "all 3 replicas Ready" deploy_ready "$NS" "$APP" 120s
check "strategy maxSurge=$SURGE maxUnavailable=$UNAVAIL" jp_eq "$SURGE/$UNAVAIL" "${D[@]}" \
  -o jsonpath='{.spec.strategy.rollingUpdate.maxSurge}/{.spec.strategy.rollingUpdate.maxUnavailable}'
answer_ok() { [[ "$(tr -d '[:space:]' <"/opt/answers/$LAB_QID/image.txt" 2>/dev/null)" == "$want" ]]; }
check "image.txt contains $want" answer_ok
finish
