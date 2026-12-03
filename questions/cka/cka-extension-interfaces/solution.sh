#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
{
  echo "CRI_ENDPOINT=$(on_node "$NODE" "awk '/^containerRuntimeEndpoint:/ {print \$2}' /var/lib/kubelet/config.yaml")"
  echo "RUNTIME_VERSION=$(k get node "$NODE" -o jsonpath='{.status.nodeInfo.containerRuntimeVersion}')"
  echo "CNI_CONFIG=$(on_node "$NODE" "ls /etc/cni/net.d/ | grep -E '\\.(conflist|conf)\$' | sort | head -1")"
  echo "DEFAULT_PROVISIONER=$(k get sc -o json | jq -r '.items[] | select(.metadata.annotations["storageclass.kubernetes.io/is-default-class"]=="true") | .provisioner' | head -1)"
} >"$OUT"
