#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
AS="--as=system:serviceaccount:$NS:$SA"
read -r d1 d2 <<<"$DECOYS"
can_read_it() { [[ $(k get secret "$SECRET" -n "$NS" "$AS" -o jsonpath='{.metadata.name}' 2>/dev/null) == "$SECRET" ]]; }
check "$SA can get Secret $SECRET" can_read_it
check "$SA cannot get Secret $d1" cannot_i get "secret/$d1" -n "$NS" "$AS"
check "$SA cannot get Secret $d2" cannot_i get "secret/$d2" -n "$NS" "$AS"
check "$SA cannot list Secrets" cannot_i list secrets -n "$NS" "$AS"
check "$SA cannot watch Secrets" cannot_i watch secrets -n "$NS" "$AS"
check "$SA cannot get $SECRET in another namespace" cannot_i get "secret/$SECRET" -n default "$AS"
check "RoleBinding $ROLE binds Role $ROLE" jp_eq "Role/$ROLE" rolebinding "$ROLE" -n "$NS" -o jsonpath='{.roleRef.kind}/{.roleRef.name}'
finish
