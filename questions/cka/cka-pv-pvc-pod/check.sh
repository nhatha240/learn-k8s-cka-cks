#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
check "PV $PV capacity $SIZE" jp_eq "$SIZE" pv "$PV" -o jsonpath='{.spec.capacity.storage}'
check "PV $PV access mode $MODE, class $SC, Retain" jp_eq "$MODE/$SC/Retain" pv "$PV" \
  -o jsonpath='{.spec.accessModes[0]}/{.spec.storageClassName}/{.spec.persistentVolumeReclaimPolicy}'
check "PV $PV uses hostPath $HOSTDIR" jp_eq "$HOSTDIR" pv "$PV" -o jsonpath='{.spec.hostPath.path}'
check "PVC $PVC is Bound to $PV" jp_eq "Bound/$PV" pvc "$PVC" -n "$NS" -o jsonpath='{.status.phase}/{.spec.volumeName}'
check "Pod $POD is Running" eventually 60 pod_running "$NS" "$POD"
mounts_claim() {
  local vol
  vol=$(k get pod "$POD" -n "$NS" -o jsonpath="{.spec.volumes[?(@.persistentVolumeClaim.claimName==\"$PVC\")].name}")
  [[ -n $vol ]] && grep -qx -- "$MOUNT" <<<"$(k get pod "$POD" -n "$NS" -o jsonpath="{.spec.containers[*].volumeMounts[?(@.name==\"$vol\")].mountPath}")"
}
check "Pod $POD mounts $PVC at $MOUNT" mounts_claim
finish
