#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k get crd -o custom-columns=NAME:.metadata.name,GROUP:.spec.group --no-headers | awk -v g="$GROUPQ" '$2==g {print $1}' | sort >"$OUT"
k apply -f - <<YAML
apiVersion: ops.lab.io/v1
kind: BackupPolicy
metadata: {name: $CRNAME, namespace: $NS}
spec: {schedule: "$SCHEDULE", retentionDays: $RETENTION, target: etcd}
YAML
