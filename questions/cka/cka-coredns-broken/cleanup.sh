#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
if [[ -d $BACKUP ]]; then
  k -n kube-system patch cm coredns --type=merge -p "$(cat "$BACKUP/cm.json")" >/dev/null
  k -n kube-system patch svc kube-dns --type=merge -p "{\"spec\":{\"selector\":$(cat "$BACKUP/selector.json")}}" >/dev/null
  k -n kube-system scale deploy coredns --replicas="$(cat "$BACKUP/replicas")" >/dev/null
  k -n kube-system rollout restart deploy coredns >/dev/null
  k -n kube-system rollout status deploy coredns --timeout=120s >/dev/null
  rm -rf "${BACKUP:?}"
fi
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
