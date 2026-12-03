#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
check "PV $PV is the original one (not recreated)" jp_eq "$LAB_QID" pv "$PV" -o jsonpath='{.metadata.labels.lab-question}'
check "PV $PV is Bound to $NSNEW/$PVC" jp_eq "Bound/$NSNEW/$PVC" pv "$PV" -o jsonpath='{.status.phase}/{.spec.claimRef.namespace}/{.spec.claimRef.name}'
check "PVC $PVC is Bound" jp_eq Bound pvc "$PVC" -n "$NSNEW" -o jsonpath='{.status.phase}'
check "Pod reader is Running" eventually 90 pod_running "$NSNEW" reader
read_ok() { [[ "$(k -n "$NSNEW" exec reader -- cat /archive/record.txt 2>/dev/null)" == "$MARK" ]]; }
check "reader sees the original data in /archive/record.txt" eventually 30 read_ok
finish
