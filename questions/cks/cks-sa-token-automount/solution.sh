#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
if [[ $MODE == serviceaccount ]]; then
  for sa in "$SA" default; do k patch sa "$sa" -n "$NS" -p '{"automountServiceAccountToken": false}'; done
  k rollout restart deploy "$APP" -n "$NS"
else
  k patch deploy "$APP" -n "$NS" -p '{"spec":{"template":{"spec":{"automountServiceAccountToken": false}}}}'
fi
k rollout status deploy "$APP" -n "$NS" --timeout=120s
