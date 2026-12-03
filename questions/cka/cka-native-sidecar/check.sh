#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
D=(deploy "$APP" -n "$NS")
check "$SIDE is an init container with restartPolicy: Always (native sidecar)" jp_eq Always "${D[@]}" \
  -o jsonpath="{.spec.template.spec.initContainers[?(@.name==\"$SIDE\")].restartPolicy}"
check "$SIDE mounts volume logs at $LOGDIR" jp_eq "$LOGDIR" "${D[@]}" \
  -o jsonpath="{.spec.template.spec.initContainers[?(@.name==\"$SIDE\")].volumeMounts[?(@.name==\"logs\")].mountPath}"
check "$SIDE is not a regular container" jp_eq "" "${D[@]}" -o jsonpath="{.spec.template.spec.containers[?(@.name==\"$SIDE\")].name}"
check "main container unchanged (only 'app')" jp_eq "app" "${D[@]}" -o jsonpath='{.spec.template.spec.containers[*].name}'
check "rollout complete" deploy_ready "$NS" "$APP" 120s
sidecar_logs() { grep -q "$MARK line" <<<"$(k logs -n "$NS" "deploy/$APP" -c "$SIDE" --tail=20 2>/dev/null)"; }
check "sidecar logs show the application log" eventually 30 sidecar_logs
finish
