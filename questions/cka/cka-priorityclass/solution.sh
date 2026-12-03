#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
highest=$(k get priorityclass -o json | jq '[.items[] | select(.metadata.name|startswith("system-")|not) | .value] | max')
if [[ $MODE == below-system ]]; then v=$(( highest - 1 )); else v=$(( highest + 1000 )); fi
k create priorityclass "$PC" --value="$v" --preemption-policy=PreemptLowerPriority
k -n "$NS" patch deploy "$APP" -p '{"spec":{"template":{"spec":{"priorityClassName":"'"$PC"'"}}}}'
k -n "$NS" rollout status deploy "$APP" --timeout=120s
