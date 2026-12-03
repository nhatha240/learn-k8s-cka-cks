#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
AS=(--as="system:serviceaccount:$NS:$SA")
check "ServiceAccount $SA exists" exists sa "$SA" -n "$NS"
check "Role $ROLE exists" exists role "$ROLE" -n "$NS"
check "RoleBinding $RB binds $ROLE to $SA" jp_eq "Role/$ROLE/$SA" rolebinding "$RB" -n "$NS" \
  -o jsonpath='{.roleRef.kind}/{.roleRef.name}/{.subjects[?(@.kind=="ServiceAccount")].name}'
for v in $VERBS; do
  check "$SA can $v $RES in $NS" can_i "$v" "$RES" -n "$NS" "${AS[@]}"
done
for v in get list watch create update delete patch; do
  [[ " $VERBS " == *" $v "* ]] && continue
  check "$SA cannot $v $RES (least privilege)" cannot_i "$v" "$RES" -n "$NS" "${AS[@]}"
done
check "$SA cannot read secrets" cannot_i get secrets -n "$NS" "${AS[@]}"
check "$SA has no access outside $NS" cannot_i "${VERBS%% *}" "$RES" -n default "${AS[@]}"
finish
