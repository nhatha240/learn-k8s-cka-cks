#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k -n "$NS" create quota tenant-quota --hard="pods=$PODS,requests.cpu=$REQCPU,requests.memory=$REQMEM"
k apply -n "$NS" -f - <<YAML
apiVersion: v1
kind: LimitRange
metadata: {name: tenant-limits}
spec:
  limits:
  - type: Container
    defaultRequest: {cpu: $DEFCPU, memory: $DEFMEM}
    default: {cpu: 500m, memory: $MAXMEM}
    max: {memory: $MAXMEM}
YAML
k -n "$NS" run quota-test --image="$IMG_NGINX"
