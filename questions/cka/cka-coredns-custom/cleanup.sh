#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
if [[ -f $BACKUP/cm.json ]]; then
  k -n kube-system patch cm coredns --type=merge -p "$(cat "$BACKUP/cm.json")" >/dev/null
  k -n kube-system rollout restart deploy coredns >/dev/null
  k -n kube-system rollout status deploy coredns --timeout=120s >/dev/null
  rm -rf "${BACKUP:?}"
fi
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
