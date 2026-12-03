#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
bad=$(k get deploy -n "$NS" -o json | jq -r '.items[] | select(.spec.template.spec as $s | ($s.hostPID // false) or ($s.hostIPC // false) or ($s.hostNetwork // false) or any($s.containers[]; .securityContext.privileged // false)) | .metadata.name' | sort)
printf '%s\n' "$bad" >"$OUT"
for n in $bad; do k scale deploy "$n" -n "$NS" --replicas=0; done
