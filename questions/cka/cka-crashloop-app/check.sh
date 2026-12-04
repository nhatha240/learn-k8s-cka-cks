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
# name=restarts of pods that are not terminating (old pods of a finished rollout vanish during the window)
restarts() { k get pods -n "$NS" -l "app=$APP" -o json | jq -r '.items[] | select(.metadata.deletionTimestamp == null) | "\(.metadata.name)=\(.status.containerStatuses[0].restartCount)"' | sort; }
# stable = after 25s no new pod appeared and no pod restarted again
# ... and every pod Ready: a pod in CrashLoopBackOff can sit out a back-off longer than the window without restarting
stable() { local a b; a=$(restarts); sleep 25; b=$(restarts); [[ -n $b ]] && [[ -z $(comm -13 <(printf '%s\n' "$a") <(printf '%s\n' "$b")) ]] && deploy_ready "$NS" "$APP" 10s; }
check "Pods stop restarting (25s window)" stable
finish
