#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
d=$(answer_dir); rm -f "$d/path.txt"
payload=$(printf 'while true; do cat %s 2>/dev/null; sleep 3; done' "$TARGET" | base64 -w0)
k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: v1
kind: Pod
metadata: {name: $POD}
spec:
  nodeName: $NODE
  containers:
  - name: main
    image: $IMG_BUSYBOX
    env: [{name: PAYLOAD, value: "$payload"}]
    command: ["sh", "-c", "eval \"\$(echo \$PAYLOAD | base64 -d)\""]
YAML
k wait -n "$NS" --for=condition=Ready pod/"$POD" --timeout=120s >/dev/null
