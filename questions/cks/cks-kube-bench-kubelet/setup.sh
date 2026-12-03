#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k create serviceaccount probe -n "$NS" --dry-run=client -o yaml | k apply -f - >/dev/null
on_node "$NODE" "mkdir -p $BACKUP && { test -f $BACKUP/config.yaml || cp -a $CFG $BACKUP/config.yaml; }"
case $FAULT in
  anonymous)   on_node "$NODE" "sed -i '/^  anonymous:/{n;s/enabled: false/enabled: true/}' $CFG" ;;
  alwaysallow) on_node "$NODE" "sed -i 's/^  mode: Webhook/  mode: AlwaysAllow/' $CFG" ;;
  readonly)    on_node "$NODE" "grep -q '^readOnlyPort:' $CFG || echo 'readOnlyPort: 10255' >>$CFG" ;;
esac
on_node "$NODE" "systemctl restart kubelet"
eventually 90 node_ready "$NODE"
