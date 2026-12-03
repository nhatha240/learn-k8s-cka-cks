#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
if [[ $MODE == mkdir ]]; then calls='"mkdir", "mkdirat"'; else calls='"chmod", "fchmod", "fchmodat", "fchmodat2"'; fi
on_node "$NODE" "mkdir -p /root/seccomp && cat >$SRC <<JSON
{
  \"defaultAction\": \"SCMP_ACT_ALLOW\",
  \"architectures\": [\"SCMP_ARCH_X86_64\", \"SCMP_ARCH_AARCH64\"],
  \"syscalls\": [
    { \"names\": [$calls], \"action\": \"SCMP_ACT_ERRNO\" }
  ]
}
JSON
rm -f $DEST/$PROFILE"
k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $DEP}
spec:
  replicas: 1
  selector: {matchLabels: {app: $DEP}}
  template:
    metadata: {labels: {app: $DEP}}
    spec:
      securityContext: {seccompProfile: {type: Unconfined}}
      containers: [{name: main, image: $IMG_BUSYBOX, command: ["sleep", "infinity"]}]
YAML
deploy_ready "$NS" "$DEP" 120s
