#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
prov=$(k get sc local-path -o jsonpath='{.provisioner}')
check "StorageClass $SC: provisioner $prov, Retain, WaitForFirstConsumer" jp_eq "$prov/Retain/WaitForFirstConsumer" sc "$SC" \
  -o jsonpath='{.provisioner}/{.reclaimPolicy}/{.volumeBindingMode}'
defaults() { k get sc -o json | jq -r '.items[] | select(.metadata.annotations["storageclass.kubernetes.io/is-default-class"]=="true") | .metadata.name'; }
check "$SC is the only default StorageClass" test "$(defaults)" == "$SC"
# WaitForFirstConsumer: the PVC binds only once the pod is scheduled, so wait for it
check "PVC $PVC has no storageClassName in its request but got $SC" eventually 90 jp_eq "$SC/Bound" pvc "$PVC" -n "$NS" -o jsonpath='{.spec.storageClassName}/{.status.phase}'
check "Pod consumer Running with /data" eventually 90 pod_running "$NS" consumer
pv_retain() { local pv; pv=$(k get pvc "$PVC" -n "$NS" -o jsonpath='{.spec.volumeName}'); [[ -n $pv ]] && jp_eq Retain pv "$pv" -o jsonpath='{.spec.persistentVolumeReclaimPolicy}'; }
check "the provisioned PV has reclaim policy Retain" pv_retain
finish
