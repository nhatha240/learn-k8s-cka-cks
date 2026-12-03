#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
case $FAULT in
  requests) k -n "$NS" patch deploy "$APP" --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/resources/requests/cpu","value":"100m"}]' ;;
  node-selector) k -n "$NS" patch deploy "$APP" --type=json -p '[{"op":"remove","path":"/spec/template/spec/nodeSelector"}]' ;;
  pvc-class)
    k -n "$NS" scale deploy "$APP" --replicas=0
    k -n "$NS" wait --for=delete pod -l "app=$APP" --timeout=60s 2>/dev/null || true
    k -n "$NS" delete pvc "$APP-data" --timeout=60s
    k apply -n "$NS" -f - <<YAML
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: $APP-data}
spec: {accessModes: [ReadWriteOnce], storageClassName: local-path, resources: {requests: {storage: 1Gi}}}
YAML
    k -n "$NS" scale deploy "$APP" --replicas=1 ;;
esac
k -n "$NS" rollout status deploy "$APP" --timeout=150s
