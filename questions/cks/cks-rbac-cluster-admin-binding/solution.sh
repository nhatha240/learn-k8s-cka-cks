#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
admins=$(k get clusterrolebindings -o json | jq -r --arg ns "$NS" '.items[] | select(.roleRef.name=="cluster-admin") | .subjects[]? | select(.kind=="ServiceAccount" and .namespace==$ns) | "\(.namespace):\(.name)"' | sort -u)
printf '%s\n' "$admins" >"$OUT"
for crb in $(k get clusterrolebindings -o json | jq -r --arg ns "$NS" '.items[] | select(.roleRef.name=="cluster-admin") | select(any(.subjects[]?; .kind=="ServiceAccount" and .namespace==$ns)) | .metadata.name'); do
  k delete clusterrolebinding "$crb"
done
