#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
strict() { local m; m=$(on_node "$NODE" "stat -c '%a %U:%G' $1"); [[ ${m#* } == root:root ]] && (( (8#${m%% *} & 8#177) == 0 )); }
for f in $FILES; do check "$f is 600 or stricter and root:root" strict "$f"; done
check "kubelet is active on $NODE" on_node "$NODE" "systemctl is-active --quiet kubelet"
check "node $NODE is Ready" eventually 60 node_ready "$NODE"
finish
