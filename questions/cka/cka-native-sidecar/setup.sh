#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k apply -n "$NS" -f - >/dev/null <<YAML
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
        command: [sh, -c, 'mkdir -p $LOGDIR; i=0; while true; do i=\$((i+1)); echo "$MARK line \$i" >> $LOGDIR/$LOGFILE; sleep 2; done']
        volumeMounts: [{name: logs, mountPath: $LOGDIR}]
      volumes: [{name: logs, emptyDir: {}}]
YAML
deploy_ready "$NS" "$APP" 120s
