#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
falco_reset() {   # default falco.yaml + empty local rules (saved by cks-tools.sh), then (re)start
  on_node "$1" "cp -a /root/lab-backup/falco/falco.yaml /root/lab-backup/falco/falco_rules.local.yaml /etc/falco/ && systemctl restart falco"
  eventually 60 on_node "$1" "systemctl is-active --quiet falco"
}
lab_ns "$NS"
on_node "$NODE" "rm -rf $(dirname "$FILE")"
falco_reset "$NODE"
