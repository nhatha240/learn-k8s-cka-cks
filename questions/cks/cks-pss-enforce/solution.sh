#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k label ns "$NS" "pod-security.kubernetes.io/enforce=$LEVEL" pod-security.kubernetes.io/enforce-version=latest --overwrite
k patch deploy "$APP" -n "$NS" --type=strategic -p '{"spec":{"template":{"spec":{
  "hostPID": false,
  "securityContext": {"runAsNonRoot": true, "runAsUser": 65532, "seccompProfile": {"type": "RuntimeDefault"}},
  "containers": [{"name": "app", "securityContext": {"privileged": false, "allowPrivilegeEscalation": false, "capabilities": {"drop": ["ALL"]}}}]}}}}'
k rollout status deploy "$APP" -n "$NS" --timeout=180s
