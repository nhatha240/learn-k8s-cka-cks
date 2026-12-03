#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
for n in lab-main-w1 lab-main-w2; do
  # shellcheck disable=SC2016  # runs on the node
  hit=$(on_node "$n" 'for c in $(crictl ps -q); do crictl exec "$c" ps -o args 2>/dev/null | grep -q "'"$PROC"'" && crictl inspect "$c" | jq -r ".status.labels[\"io.kubernetes.pod.namespace\"] + \"/\" + .status.labels[\"io.kubernetes.pod.name\"]"; done')
  [[ -n $hit ]] && break
done
echo "$hit" >"$OUT"
k delete pod "${hit#*/}" -n "${hit%%/*}" --wait=true
