#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node "$NODE" "apparmor_parser -r $SRC"
k apply -n "$NS" -f - <<YAML
apiVersion: v1
kind: Pod
metadata: {name: $POD}
spec:
  nodeName: $NODE
  containers:
  - name: main
    image: $IMG_BUSYBOX
    command: ["sleep", "3600"]
    securityContext:
      appArmorProfile: {type: Localhost, localhostProfile: $PROFILE}
YAML
k wait -n "$NS" --for=condition=Ready pod/"$POD" --timeout=90s
