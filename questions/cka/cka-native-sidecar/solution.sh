#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k -n "$NS" patch deploy "$APP" --type=strategic -p "$(cat <<JSON
{"spec":{"template":{"spec":{"initContainers":[{"name":"$SIDE","image":"$IMG_BUSYBOX","restartPolicy":"Always",
 "command":["sh","-c","tail -F $LOGDIR/$LOGFILE"],"volumeMounts":[{"name":"logs","mountPath":"$LOGDIR"}]}]}}}}
JSON
)"
k -n "$NS" rollout status deploy "$APP" --timeout=120s
