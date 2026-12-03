#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k patch deploy "$APP" -n "$NS" --type=strategic -p '{"spec":{"template":{"spec":{
  "volumes": [{"name": "work", "emptyDir": {}}],
  "containers": [{"name": "app",
    "securityContext": {"readOnlyRootFilesystem": true, "runAsUser": '"$RUNAS"', "runAsNonRoot": true, "allowPrivilegeEscalation": false},
    "volumeMounts": [{"name": "work", "mountPath": "'"$DIR"'"}]}]}}}}'
k rollout status deploy "$APP" -n "$NS" --timeout=180s
