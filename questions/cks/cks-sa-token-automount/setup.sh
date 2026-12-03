#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k create serviceaccount "$SA" -n "$NS" --dry-run=client -o yaml | k apply -f - >/dev/null
for d in "$APP" "$OTHER"; do
  [[ $d == "$OTHER" && $MODE != pod ]] && continue
  k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $d}
spec:
  replicas: 1
  selector: {matchLabels: {app: $d}}
  template:
    metadata: {labels: {app: $d}}
    spec:
      serviceAccountName: $SA
      containers: [{name: main, image: $IMG_BUSYBOX, command: ["sleep", "infinity"]}]
YAML
  deploy_ready "$NS" "$d" 120s
done
