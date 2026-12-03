#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k apply -f - <<YAML
apiVersion: v1
kind: PersistentVolume
metadata: {name: $PV}
spec:
  capacity: {storage: $SIZE}
  accessModes: [$MODE]
  storageClassName: $SC
  persistentVolumeReclaimPolicy: Retain
  hostPath: {path: $HOSTDIR, type: DirectoryOrCreate}
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: $PVC, namespace: $NS}
spec:
  accessModes: [$MODE]
  storageClassName: $SC
  resources: {requests: {storage: $SIZE}}
---
apiVersion: v1
kind: Pod
metadata: {name: $POD, namespace: $NS}
spec:
  containers:
  - name: main
    image: $IMG_BUSYBOX
    command: [sleep, "3600"]
    volumeMounts: [{name: data, mountPath: $MOUNT}]
  volumes: [{name: data, persistentVolumeClaim: {claimName: $PVC}}]
YAML
