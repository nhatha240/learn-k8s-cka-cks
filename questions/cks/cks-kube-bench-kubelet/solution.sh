#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node "$NODE" "
  sed -i '/^  anonymous:/{n;s/enabled: true/enabled: false/}' $CFG
  sed -i 's/^  mode: AlwaysAllow/  mode: Webhook/' $CFG
  sed -i '/^readOnlyPort:/d' $CFG
  systemctl restart kubelet"
eventually 90 node_ready "$NODE"
