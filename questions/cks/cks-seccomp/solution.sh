#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node "$NODE" "mkdir -p $DEST && cp $SRC $DEST/$PROFILE"
k apply -n "$NS" -f - <<YAML
apiVersion: v1
kind: Pod
metadata: {name: $POD}
spec:
  nodeName: $NODE
  securityContext:
    seccompProfile: {type: Localhost, localhostProfile: profiles/$PROFILE}
  containers: [{name: main, image: $IMG_BUSYBOX, command: ["sleep", "3600"]}]
YAML
k patch deploy "$DEP" -n "$NS" -p '{"spec":{"template":{"spec":{"securityContext":{"seccompProfile":{"type":"RuntimeDefault"}}}}}}'
k wait -n "$NS" --for=condition=Ready pod/"$POD" --timeout=90s
k rollout status deploy "$DEP" -n "$NS" --timeout=120s
