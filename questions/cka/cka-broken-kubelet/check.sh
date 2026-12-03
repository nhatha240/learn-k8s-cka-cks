#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
check "kubelet is active on $NODE" eventually 30 on_node "$NODE" "systemctl is-active --quiet kubelet"
check "kubelet is enabled at boot on $NODE" on_node "$NODE" "systemctl is-enabled --quiet kubelet"
# shellcheck disable=SC2016  # expanded on the node, not here
check "kubelet has been up for at least 15s (not crash-looping)" eventually 45 on_node "$NODE" \
  'ts=$(systemctl show kubelet -p ActiveEnterTimestampMonotonic --value); now=$(cut -d. -f1 /proc/uptime); [ "$ts" -gt 0 ] && [ $(( now - ts/1000000 )) -ge 15 ] && systemctl is-active --quiet kubelet'
check "node $NODE is Ready" eventually 90 node_ready "$NODE"
finish
