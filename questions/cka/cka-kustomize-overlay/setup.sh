#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
sudo rm -rf "${BASEDIR:?}"; sudo mkdir -p "$BASEDIR/base"; sudo chown -R ubuntu:ubuntu "$(dirname "$BASEDIR")"
cat >"$BASEDIR/base/deployment.yaml" <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $APP}
spec:
  replicas: 1
  selector: {matchLabels: {app: $APP}}
  template:
    metadata: {labels: {app: $APP}}
    spec:
      containers:
      - name: app
        image: $IMG_BUSYBOX
        command: [sh, -c, 'echo "LOG_LEVEL=\$LOG_LEVEL"; sleep 86400']
        envFrom: [{configMapRef: {name: app-config}}]
YAML
cat >"$BASEDIR/base/service.yaml" <<YAML
apiVersion: v1
kind: Service
metadata: {name: $APP}
spec: {selector: {app: $APP}, ports: [{port: 80, targetPort: 8080}]}
YAML
cat >"$BASEDIR/base/kustomization.yaml" <<YAML
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources: [deployment.yaml, service.yaml]
configMapGenerator:
- name: app-config
  literals: [LOG_LEVEL=debug]
YAML
