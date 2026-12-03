#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k apply -n "$NS" -f - <<YAML
apiVersion: v1
kind: Service
metadata: {name: $SVC}
spec: {clusterIP: None, selector: {app: $STS}, ports: [{port: 80}]}
---
apiVersion: apps/v1
kind: StatefulSet
metadata: {name: $STS}
spec:
  serviceName: $SVC
  replicas: 2
  selector: {matchLabels: {app: $STS}}
  template:
    metadata: {labels: {app: $STS}}
    spec:
      containers:
      - {name: nginx, image: $IMG_NGINX, ports: [{containerPort: 80}], volumeMounts: [{name: data, mountPath: $MOUNT}]}
  volumeClaimTemplates:
  - metadata: {name: data}
    spec: {accessModes: [ReadWriteOnce], storageClassName: local-path, resources: {requests: {storage: $SIZE}}}
YAML
