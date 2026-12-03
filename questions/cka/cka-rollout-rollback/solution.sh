#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k -n "$NS" rollout history deploy "$APP" --revision="$REV" | awk '/Image:/ {print $2}' >"/opt/answers/$LAB_QID/image.txt"
k -n "$NS" rollout undo deploy "$APP" --to-revision="$REV"
k -n "$NS" patch deploy "$APP" -p '{"spec":{"strategy":{"rollingUpdate":{"maxSurge":'"$( [[ $SURGE == *% ]] && echo "\"$SURGE\"" || echo "$SURGE")"',"maxUnavailable":'"$UNAVAIL"'}}}}'
k -n "$NS" rollout status deploy "$APP" --timeout=180s
