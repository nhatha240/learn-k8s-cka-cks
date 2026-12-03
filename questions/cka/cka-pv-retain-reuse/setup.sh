#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NSOLD" "$NSNEW"
on_node "$NODE" "mkdir -p $DIR && echo $MARK > $DIR/record.txt"
k apply -f - >/dev/null <<YAML
apiVersion: v1
kind: PersistentVolume
metadata: {name: $PV, labels: {lab-question: $LAB_QID}}
spec:
  capacity: {storage: 1Gi}
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: archive
  local: {path: $DIR}
  nodeAffinity:
    required:
      nodeSelectorTerms: [{matchExpressions: [{key: kubernetes.io/hostname, operator: In, values: [$NODE]}]}]
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: old-claim, namespace: $NSOLD}
spec: {accessModes: [ReadWriteOnce], storageClassName: archive, volumeName: $PV, resources: {requests: {storage: 1Gi}}}
YAML
eventually 60 jp_eq Bound pvc old-claim -n "$NSOLD" -o jsonpath='{.status.phase}'
k -n "$NSOLD" delete pvc old-claim --wait=true >/dev/null
eventually 60 jp_eq Released pv "$PV" -o jsonpath='{.status.phase}'
