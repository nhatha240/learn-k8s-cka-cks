#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
cid=$(k get pod "$POD" -n "$NS" -o jsonpath='{.status.containerStatuses[0].containerID}'); cid=${cid#containerd://}
# shellcheck disable=SC2016  # runs on the node
path=$(on_node "$NODE" 'pid=$(crictl inspect --output go-template --template "{{.info.pid}}" '"$cid"'); timeout 8 strace -f -e trace=openat -p $pid 2>&1 | grep -o "\"/[^\"]*\.key\"" | head -1 | tr -d "\""')
echo "$path" >"$OUT"
