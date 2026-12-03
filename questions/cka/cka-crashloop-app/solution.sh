#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
case $FAULT in
  cm-key) k -n "$NS" patch deploy "$APP" --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/env/0/valueFrom/configMapKeyRef/key","value":"mode"}]' ;;
  command) k -n "$NS" patch deploy "$APP" --type=json -p '[{"op":"remove","path":"/spec/template/spec/containers/0/command"}]' ;;
  liveness-port) k -n "$NS" patch deploy "$APP" --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/livenessProbe/httpGet/port","value":80}]' ;;
esac
k -n "$NS" rollout status deploy "$APP" --timeout=120s
