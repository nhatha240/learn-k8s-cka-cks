#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
mkdir -p "$BASEDIR/overlays/prod"
cat >"$BASEDIR/overlays/prod/kustomization.yaml" <<YAML
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: $NS
namePrefix: prod-
resources: [../../base]
labels:
- pairs: {env: $ENVL}
replicas:
- {name: $APP, count: $REPLICAS}
configMapGenerator:
- name: app-config
  behavior: replace
  literals: [LOG_LEVEL=$LEVEL]
YAML
k create ns "$NS" --dry-run=client -o yaml | k apply -f -
k apply -k "$BASEDIR/overlays/prod"
