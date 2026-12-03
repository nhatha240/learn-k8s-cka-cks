#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
if [[ $FAULT == calico-image ]]; then
  img=$(on_node lab-upg-cp "cat /root/lab-backup/$LAB_QID/image")
  k -n kube-system set image ds/calico-node "calico-node=$img"
fi
# For a missing CNI config/binary: recreating calico-node re-runs its install-cni init container.
k -n kube-system delete pod -l k8s-app=calico-node --field-selector "spec.nodeName=$NODE"
sleep 5
k -n kube-system wait pod -l k8s-app=calico-node --field-selector "spec.nodeName=$NODE" --for=condition=Ready --timeout=180s
k run "$POD" -n default --image="$IMG_BUSYBOX" --overrides='{"spec":{"nodeName":"'"$NODE"'"}}' -- sleep 3600
