#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
sed -i -e "s#^FROM .*#FROM $BASE#" -e "/$SECRETENV/d" -e "s#^USER .*#USER $RUNAS#" "$DIR/Dockerfile"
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
      securityContext:
        runAsNonRoot: true
        runAsUser: $RUNAS
        seccompProfile: {type: RuntimeDefault}
      containers:
      - name: app
        image: $IMG_BUSYBOX
        command: ["sleep", "infinity"]
        securityContext:
          allowPrivilegeEscalation: false
          capabilities: {drop: ["ALL"]}
YAML
k apply -f "$DIR/deploy.yaml"
k rollout status deploy "$APP" -n "$NS" --timeout=120s
