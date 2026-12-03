#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k label ns "$NS" pod-security.kubernetes.io/enforce=restricted pod-security.kubernetes.io/warn=restricted --overwrite >/dev/null
sudo rm -rf "${DIR:?}"; sudo mkdir -p "$DIR" && sudo chown ubuntu:ubuntu "$DIR"
cat >"$DIR/Dockerfile" <<DF
FROM ${BASE%%:*}:latest
ENV $SECRETENV=prod-$LAB_SEED-do-not-share
WORKDIR /app
COPY build/$APP /app/$APP
EXPOSE 8080
USER root
CMD ["/app/$APP"]
DF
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
      hostNetwork: true
      containers:
      - name: app
        image: $IMG_BUSYBOX
        command: ["sleep", "infinity"]
        securityContext:
          privileged: true
          runAsUser: 0
YAML
