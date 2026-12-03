#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
clean_scan() { [[ $(trivy config -q --severity "$SEVS" --format json "$DIR" 2>/dev/null | jq '[.Results[]?.Misconfigurations[]? | select(.Status=="FAIL")] | length') == 0 ]]; }
same() { [[ $(k get deploy "$APP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].image} {.spec.template.spec.containers[0].command} {.spec.template.spec.containers[0].resources.limits.memory}') == "$IMG_BUSYBOX [\"sleep\",\"infinity\"] 64Mi" ]]; }
not_hostns() { [[ -z $(k get deploy "$APP" -n "$NS" -o jsonpath='{.spec.template.spec.hostPID}{.spec.template.spec.hostNetwork}{.spec.template.spec.hostIPC}' | tr -d 'false') ]]; }
check "trivy config reports no $SEVS misconfigurations in $DIR" clean_scan
check "Deployment $APP was applied with the same image, command and limits" same
check "the pod no longer shares a host namespace" not_hostns
check "Deployment $APP is ready" deploy_ready "$NS" "$APP" 120s
finish
