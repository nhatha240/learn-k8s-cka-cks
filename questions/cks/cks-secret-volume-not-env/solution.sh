#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k patch deploy "$APP" -n "$NS" --type=json -p '[
  {"op":"remove","path":"/spec/template/spec/containers/0/env"},
  {"op":"add","path":"/spec/template/spec/volumes","value":[{"name":"db-secret","secret":{"secretName":"'"$SECRET"'"}}]},
  {"op":"add","path":"/spec/template/spec/containers/0/volumeMounts","value":[{"name":"db-secret","mountPath":"'"$MOUNT"'","readOnly":true}]}]'
k rollout status deploy "$APP" -n "$NS" --timeout=180s
