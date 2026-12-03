#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
d=$(answer_dir); rm -f "$d/pod.txt"
i=0
for p in worker-a worker-b worker-c worker-d; do
  node=lab-main-w$(( (i % 2) + 1 )); i=$((i+1))
  if [[ $p == "$BAD" ]]; then script="printf '#!/bin/sh\\nwhile true; do sleep 5; done\\n' >/tmp/$PROC; chmod +x /tmp/$PROC; exec /tmp/$PROC"
  else script="exec sleep 2147483647"; fi
  payload=$(printf '%s' "$script" | base64 -w0)
  k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: v1
kind: Pod
metadata: {name: $p, labels: {app: batch}}
spec:
  nodeName: $node
  containers:
  - name: main
    image: $IMG_BUSYBOX
    env: [{name: PAYLOAD, value: "$payload"}]
    command: ["sh", "-c", "eval \"\$(echo \$PAYLOAD | base64 -d)\""]
YAML
done
pods_ready "$NS" app=batch 120s
