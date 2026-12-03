#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k apply -n "$NS" -f - <<YAML
apiVersion: v1
kind: Service
metadata: {name: $SVC}
spec:
  type: NodePort
  selector: {app: $APP}
  ports: [{port: $PORT, targetPort: web, nodePort: $NODEPORT}]
YAML
