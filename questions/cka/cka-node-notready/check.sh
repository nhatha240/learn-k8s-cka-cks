#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
check "containerd is active and enabled on $NODE" on_node "$NODE" "systemctl is-active --quiet containerd && systemctl is-enabled --quiet containerd"
check "kubelet is active on $NODE" on_node "$NODE" "systemctl is-active --quiet kubelet"
check "kubelet talks to the container runtime" on_node "$NODE" "crictl --timeout 5s info >/dev/null && grep -q 'containerRuntimeEndpoint: unix:///var/run/containerd/containerd.sock\\|containerRuntimeEndpoint: unix:///run/containerd/containerd.sock' /var/lib/kubelet/config.yaml"
check "node $NODE is Ready" eventually 120 node_ready "$NODE"
finish
