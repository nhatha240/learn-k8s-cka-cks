#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
prov=$(k get sc local-path -o jsonpath='{.provisioner}')
k apply -f - <<YAML
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: $SC
  annotations: {storageclass.kubernetes.io/is-default-class: "true"}
provisioner: $prov
reclaimPolicy: Retain
volumeBindingMode: WaitForFirstConsumer
YAML
k annotate sc local-path storageclass.kubernetes.io/is-default-class=false --overwrite
# the DefaultStorageClass admission plugin reads an informer cache: wait until it hands out the new default
new_default() { [[ $(k create -n "$NS" --dry-run=server -o jsonpath='{.spec.storageClassName}' -f - 2>/dev/null <<YAML
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: probe-default}
spec: {accessModes: [ReadWriteOnce], resources: {requests: {storage: 1Mi}}}
YAML
) == "$SC" ]]; }
eventually 60 new_default
k apply -n "$NS" -f - <<YAML
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: $PVC}
spec: {accessModes: [ReadWriteOnce], resources: {requests: {storage: $SIZE}}}
---
apiVersion: v1
kind: Pod
metadata: {name: consumer}
spec:
  containers: [{name: c, image: $IMG_BUSYBOX, command: [sleep, "3600"], volumeMounts: [{name: d, mountPath: /data}]}]
  volumes: [{name: d, persistentVolumeClaim: {claimName: $PVC}}]
YAML
