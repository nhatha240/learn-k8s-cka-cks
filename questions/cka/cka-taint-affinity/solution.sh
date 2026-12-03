#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k apply -n "$NS" -f - <<YAML
apiVersion: v1
kind: Pod
metadata: {name: $POD}
spec:
  tolerations: [{key: $TKEY, operator: Equal, value: $TVAL, effect: $EFFECT}]
  affinity:
    nodeAffinity:
      requiredDuringSchedulingIgnoredDuringExecution:
        nodeSelectorTerms:
        - matchExpressions: [{key: $LKEY, operator: In, values: [$LVAL]}]
  containers: [{name: nginx, image: $IMG_NGINX}]
YAML
