#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
falco_off() {     # default falco.yaml + empty local rules back, then stop it again (Falco is off by default)
  on_node "$1" "cp -a /root/lab-backup/falco/falco.yaml /root/lab-backup/falco/falco_rules.local.yaml /etc/falco/; systemctl stop falco; true"
}
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
for n in lab-main-w1 lab-main-w2; do falco_off "$n"; done
rm -f "$OUT"
