#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k patch pv "$PV" --type=json -p '[{"op":"remove","path":"/spec/claimRef"}]'
k apply -n "$NSNEW" -f - <<YAML
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: $PVC}
spec: {accessModes: [ReadWriteOnce], storageClassName: archive, volumeName: $PV, resources: {requests: {storage: 1Gi}}}
---
apiVersion: v1
kind: Pod
metadata: {name: reader}
spec:
  containers: [{name: c, image: $IMG_BUSYBOX, command: [sleep, "3600"], volumeMounts: [{name: a, mountPath: /archive}]}]
  volumes: [{name: a, persistentVolumeClaim: {claimName: $PVC}}]
YAML
