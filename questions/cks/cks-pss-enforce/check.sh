#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
enforced() { [[ $(k get ns "$NS" -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}') == "$LEVEL" ]]; }
# a server-side dry-run of the same label lists every running pod that violates the level
no_violations() { local w; w=$(k label ns "$NS" "pod-security.kubernetes.io/enforce=$LEVEL" --overwrite --dry-run=server 2>&1); ! grep -qi 'violate' <<<"$w"; }
rejects_bad() { ! k run "bad-$LAB_SEED" -n "$NS" --image="$IMG_BUSYBOX" --dry-run=server --overrides='{"spec":{"hostPID":true,"containers":[{"name":"x","image":"'"$IMG_BUSYBOX"'","securityContext":{"privileged":true}}]}}' >/dev/null 2>&1; }
serves() { body_is "$APP" "http://$(k get svc "$APP" -n "$NS" -o jsonpath='{.spec.clusterIP}')/"; }
check "namespace $NS enforces $LEVEL" enforced
check "a privileged pod is rejected in $NS" rejects_bad
check "Deployment $APP has all replicas ready" deploy_ready "$NS" "$APP" 120s
check "no running pod violates $LEVEL" eventually 60 no_violations
check "$APP still answers on its Service" eventually 30 serves
finish
