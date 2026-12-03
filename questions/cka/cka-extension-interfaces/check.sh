#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
val() { grep -E "^$1=" "$OUT" 2>/dev/null | head -1 | cut -d= -f2- | tr -d '[:space:]'; }
cri=$(on_node "$NODE" "awk '/^containerRuntimeEndpoint:/ {print \$2}' /var/lib/kubelet/config.yaml")
rt=$(k get node "$NODE" -o jsonpath='{.status.nodeInfo.containerRuntimeVersion}')
cni=$(on_node "$NODE" "ls /etc/cni/net.d/ | grep -E '\\.(conflist|conf)\$' | sort | head -1")
prov=$(k get sc -o json | jq -r '.items[] | select(.metadata.annotations["storageclass.kubernetes.io/is-default-class"]=="true") | .provisioner' | head -1)
# /var/run is a symlink to /run: accept either spelling
norm() { local s=${1#unix://}; echo "${s#/var}"; }
check "$OUT exists" test -s "$OUT"
check "CRI_ENDPOINT matches the kubelet config" test "$(norm "$(val CRI_ENDPOINT)")" == "$(norm "$cri")"
check "RUNTIME_VERSION is $rt" test "$(val RUNTIME_VERSION)" == "$rt"
check "CNI_CONFIG is $cni" test "$(val CNI_CONFIG)" == "$cni"
check "DEFAULT_PROVISIONER is $prov" test "$(val DEFAULT_PROVISIONER)" == "$prov"
finish
