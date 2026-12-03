#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
id=$(k get pods -n "$NS" -l "app=$APP" -o jsonpath='{.items[0].status.containerStatuses[0].imageID}')
k set image deploy/"$APP" -n "$NS" "nginx=${IMG_NGINX%:*}@${id##*@}"
k rollout status deploy "$APP" -n "$NS" --timeout=120s
