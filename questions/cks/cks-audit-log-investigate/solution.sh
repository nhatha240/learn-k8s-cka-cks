#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
u=$(jq -r --arg s "$SECRET" 'select(.verb=="delete" and .objectRef.resource=="secrets" and .objectRef.name==$s and .responseStatus.code<300) | .user.username' "$LOG" | head -1)
echo "$u" >"$OUT"
rb=$(k get rolebindings -n "$NS" -o json | jq -r --arg u "$u" '.items[] | select(any(.subjects[]?; .kind=="User" and .name==$u)) | .metadata.name')
k delete rolebinding "$rb" -n "$NS"
