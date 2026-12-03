#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
answer_dir >/dev/null; rm -f "${OUT:?}"
h=$(_lab_hash target); T=$(( h % 5 + 1 ))
teams=(red blue green)
for i in 1 2 3 4 5; do
  team=${teams[$(( (h / 7 + i) % 3 ))]}
  cmd="while true; do echo info heartbeat \$(date +%s); sleep 5; done"
  if [[ $MODE == restarts ]]; then
    if (( i == T )); then cmd="echo starting; sleep 2; exit 1"; else cmd="sleep 86400"; fi
  elif [[ $MODE == logline && $i == "$T" ]]; then
    cmd="while true; do echo '$ERR'; sleep 5; done"
  fi
  k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: v1
kind: Pod
metadata: {name: worker-$i, labels: {app: worker, team: $team}}
spec:
  restartPolicy: Always
  containers: [{name: main, image: $IMG_BUSYBOX, command: [sh, -c, "$cmd"]}]
YAML
done
# the restart-target needs time to rack up restarts
if [[ $MODE == restarts ]]; then sleep 40; fi
