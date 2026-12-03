#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
VAL="S3cr3t-$LAB_SEED-$NSW"
pods() { k get pods -n "$NS" -l "app=$APP" --field-selector=status.phase=Running -o name; }
no_env() { local p; for p in $(pods); do grep -q "$VAL" <<<"$(k exec -n "$NS" "$p" -- env)" && return 1; done; [[ -n $(pods) ]]; }
file_ok() { local p; p=$(pods | head -1); [[ $(k exec -n "$NS" "$p" -- cat "$MOUNT/$KEY") == "$VAL" ]]; }
ro_mount() { local p; p=$(pods | head -1); ! k exec -n "$NS" "$p" -- touch "$MOUNT/lab-probe" 2>/dev/null; }
from_secret() { [[ $(k get deploy "$APP" -n "$NS" -o json | jq -r --arg m "$MOUNT" --arg s "$SECRET" '.spec.template.spec as $p | $p.containers[0].volumeMounts[]? | select(.mountPath==$m) | .name as $n | $p.volumes[] | select(.name==$n) | .secret.secretName==$s') == true ]]; }
check "Deployment $APP is fully ready" deploy_ready "$NS" "$APP" 120s
check "no pod has the password in its environment" eventually 60 no_env
check "$MOUNT is a volume of Secret $SECRET" from_secret
check "the password is in $MOUNT/$KEY" file_ok
check "the secret volume is read-only" ro_mount
finish
