#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
api_up() { [[ "$(k get --raw /readyz --request-timeout=5s 2>/dev/null)" == ok ]]; }
check "API server of lab-upgrade answers /readyz" eventually 120 api_up
check "kube-apiserver static pod is Ready" eventually 60 pods_ready kube-system component=kube-apiserver 5s
nodes_ready() { local out; out=$(k get nodes --no-headers 2>/dev/null) && [[ -n $out ]] && ! grep -qv ' Ready' <<<"$out"; }
check "all nodes Ready" eventually 60 nodes_ready
check "API server uses the cluster CA-signed serving cert" on_node lab-upg-cp "grep -q -- '--tls-cert-file=/etc/kubernetes/pki/apiserver.crt' $MANIFEST"
check "API server stays up (no restarts for 20s)" on_node lab-upg-cp \
  "a=\$(crictl ps --name '^kube-apiserver\$' --state running -q); sleep 20; b=\$(crictl ps --name '^kube-apiserver\$' --state running -q); [ -n \"\$a\" ] && [ \"\$a\" = \"\$b\" ]"
finish
