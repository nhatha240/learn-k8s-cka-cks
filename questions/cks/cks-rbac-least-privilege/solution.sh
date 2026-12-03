#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k -n "$NS" create role "$ROLE" --verb=get,list,watch --resource="$RES"
k -n "$NS" patch role "$ROLE" --type=json -p '[{"op":"add","path":"/rules/-","value":{"apiGroups":["apps"],"resources":["deployments"],"verbs":["get","create","update","patch"]}}]'
k -n "$NS" create rolebinding "$ROLE" --role="$ROLE" --serviceaccount="$NS:$SA"
if [[ $MODE == rolebinding ]]; then k -n "$NS" delete rolebinding "$OLD"; else k delete clusterrolebinding "$OLD"; fi
