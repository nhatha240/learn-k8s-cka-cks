#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k apply -f - <<YAML
apiVersion: node.k8s.io/v1
kind: RuntimeClass
metadata: {name: $RC}
handler: runsc
YAML
k patch deploy "$APP" -n "$NS" -p '{"spec":{"template":{"spec":{"runtimeClassName":"'"$RC"'"}}}}'
k rollout status deploy "$APP" -n "$NS" --timeout=180s
