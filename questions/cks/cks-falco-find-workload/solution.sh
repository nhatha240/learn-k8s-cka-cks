#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
cid=""
for n in lab-main-w1 lab-main-w2; do
  line=$(eventually 60 on_node "$n" "journalctl -u falco --no-pager -o cat | grep -F '$FILE' | grep -q container_id" && on_node "$n" "journalctl -u falco --no-pager -o cat | grep -F '$FILE' | tail -1")
  cid=$(grep -oE 'container_id=[0-9a-f]+' <<<"$line" | head -1 | cut -d= -f2)
  [[ -n $cid && $cid != host ]] && { node=$n; break; }
done
pod=$(on_node "$node" "crictl inspect $cid | jq -r '.status.labels[\"io.kubernetes.pod.name\"]'")
dep=$(k get pod "$pod" -n "$NS" -o jsonpath='{.metadata.labels.app}')
echo "$dep" >"$OUT"
k scale deploy "$dep" -n "$NS" --replicas=0
