#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k create serviceaccount "$SA" -n "$NS" --dry-run=client -o yaml | k apply -f - >/dev/null
for s in "$SECRET" $DECOYS; do
  k create secret generic "$s" -n "$NS" --from-literal=value="$(head -c 12 /dev/urandom | base64)" --dry-run=client -o yaml | k apply -f - >/dev/null
done
