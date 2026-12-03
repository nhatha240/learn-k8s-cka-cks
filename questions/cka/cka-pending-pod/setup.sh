#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
CPU=50m NODESEL="" VOL="" MOUNT=""
case $FAULT in
  requests)      CPU=64 ;;
  node-selector) NODESEL="nodeSelector: {disktype: nvme-ultra}" ;;
  pvc-class)
    k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: $APP-data}
spec: {accessModes: [ReadWriteOnce], storageClassName: fast-ssd, resources: {requests: {storage: 1Gi}}}
YAML
    VOL="volumes: [{name: data, persistentVolumeClaim: {claimName: $APP-data}}]"
    MOUNT="volumeMounts: [{name: data, mountPath: /data}]" ;;
esac
k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $APP}
spec:
  replicas: 1
  selector: {matchLabels: {app: $APP}}
  template:
    metadata: {labels: {app: $APP}}
    spec:
      $NODESEL
      containers:
      - name: main
        image: $IMG_BUSYBOX
        command: [sleep, "86400"]
        resources: {requests: {cpu: "$CPU", memory: $MEM}}
        $MOUNT
      $VOL
YAML
