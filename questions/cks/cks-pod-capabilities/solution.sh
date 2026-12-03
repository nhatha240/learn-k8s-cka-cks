#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k patch deploy "$APP" -n "$NS" --type=strategic -p '{"spec":{"template":{"spec":{"containers":[{"name":"web",
  "securityContext":{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"],"add":["NET_BIND_SERVICE"]}}}]}}}}'
k rollout status deploy "$APP" -n "$NS" --timeout=120s
