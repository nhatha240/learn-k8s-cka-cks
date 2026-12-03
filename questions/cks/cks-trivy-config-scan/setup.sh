#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
sudo rm -rf "${DIR:?}"; sudo mkdir -p "$DIR" && sudo chown ubuntu:ubuntu "$DIR"
cat >"$DIR/deploy.yaml" <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $APP
  namespace: $NS
spec:
  replicas: 1
  selector: {matchLabels: {app: $APP}}
  template:
    metadata: {labels: {app: $APP}}
    spec:
      $HOSTNS: true
      containers:
      - name: app
        image: $IMG_BUSYBOX
        command: ["sleep", "infinity"]
        securityContext:
          privileged: true
          runAsUser: 0
        resources:
          requests: {cpu: 50m, memory: 32Mi}
          limits: {cpu: 100m, memory: 64Mi}
YAML
