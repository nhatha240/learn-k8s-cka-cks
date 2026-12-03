#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
expected() { k get crd -o json | jq -r --arg g "$GROUPQ" '.items[] | select(.spec.group==$g) | .metadata.name' | sort; }
list_ok() { [[ -s $OUT && "$(sed -e 's/[[:space:]]*$//' -e '/^$/d' "$OUT")" == "$(expected)" ]]; }
check "$OUT lists exactly the CRDs of group $GROUPQ" list_ok
BP=(backuppolicies.ops.lab.io "$CRNAME" -n "$NS")
check "BackupPolicy $CRNAME exists in $NS" exists "${BP[@]}"
check "schedule is '$SCHEDULE'" jp_eq "$SCHEDULE" "${BP[@]}" -o jsonpath='{.spec.schedule}'
check "retentionDays is $RETENTION" jp_eq "$RETENTION" "${BP[@]}" -o jsonpath='{.spec.retentionDays}'
check "target is etcd" jp_eq etcd "${BP[@]}" -o jsonpath='{.spec.target}'
finish
