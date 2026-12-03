#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k create serviceaccount "$SA" -n "$NS" --dry-run=client -o yaml | k apply -f - >/dev/null
if [[ $MODE == rolebinding ]]; then
  k create rolebinding "$OLD" -n "$NS" --clusterrole=admin --serviceaccount="$NS:$SA" --dry-run=client -o yaml | k apply -f - >/dev/null
else
  k create clusterrolebinding "$OLD" --clusterrole=edit --serviceaccount="$NS:$SA" --dry-run=client -o yaml | k apply -f - >/dev/null
  k label clusterrolebinding "$OLD" lab-question="$LAB_QID" --overwrite >/dev/null
fi
