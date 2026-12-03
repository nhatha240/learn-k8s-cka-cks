#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
D=(deploy "$APP" -n "$NS")
check "image unchanged ($IMG_NGINX)" jp_eq "$IMG_NGINX" "${D[@]}" -o jsonpath='{.spec.template.spec.containers[0].image}'
check "all replicas Ready" deploy_ready "$NS" "$APP" 120s
check "APP_MODE comes from ConfigMap $CM key mode" jp_eq "$CM/mode" "${D[@]}" \
  -o jsonpath='{.spec.template.spec.containers[0].env[?(@.name=="APP_MODE")].valueFrom.configMapKeyRef.name}/{.spec.template.spec.containers[0].env[?(@.name=="APP_MODE")].valueFrom.configMapKeyRef.key}'
env_ok() { [[ "$(k -n "$NS" exec "deploy/$APP" -- printenv APP_MODE 2>/dev/null)" == "$MODE" ]]; }
check "container sees APP_MODE=$MODE" eventually 30 env_ok
check "an HTTP liveness probe is still configured" jp_match '[0-9a-z]' "${D[@]}" -o jsonpath='{.spec.template.spec.containers[0].livenessProbe.httpGet.port}'
restarts() { k get pods -n "$NS" -l "app=$APP" -o jsonpath='{range .items[*]}{.status.containerStatuses[0].restartCount}{" "}{end}'; }
stable() { local a b; a=$(restarts); sleep 25; b=$(restarts); [[ -n $a && $a == "$b" ]]; }
check "Pods stop restarting (25s window)" stable
finish
