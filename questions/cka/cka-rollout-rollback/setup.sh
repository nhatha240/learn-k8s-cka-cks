#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
answer_dir >/dev/null; rm -f "/opt/answers/$LAB_QID/image.txt"
tags=("${IMG_NGINX#*:}" "${IMG_REV2#*:}" "${IMG_REV3#*:}" "9.9.9-broken")
k -n "$NS" create deploy "$APP" --image="nginx:${tags[0]}" --replicas=3 --dry-run=client -o yaml | k apply -f - >/dev/null
deploy_ready "$NS" "$APP" 180s
for i in 1 2; do
  k -n "$NS" set image deploy "$APP" "nginx=nginx:${tags[$i]}" >/dev/null
  k -n "$NS" annotate deploy "$APP" kubernetes.io/change-cause="release $((i+1))" --overwrite >/dev/null
  deploy_ready "$NS" "$APP" 180s
done
k -n "$NS" set image deploy "$APP" "nginx=nginx:${tags[3]}" >/dev/null
k -n "$NS" annotate deploy "$APP" kubernetes.io/change-cause="release 4" --overwrite >/dev/null
