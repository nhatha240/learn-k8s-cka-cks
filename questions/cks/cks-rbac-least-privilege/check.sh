#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
AS="--as=system:serviceaccount:$NS:$SA"
old_gone() { if [[ $MODE == rolebinding ]]; then missing rolebinding "$OLD" -n "$NS"; else missing clusterrolebinding "$OLD"; fi; }
role_and_binding() { exists role "$ROLE" -n "$NS" && exists rolebinding "$ROLE" -n "$NS"; }
reads_res()   { can_i list "$RES" -n "$NS" "$AS" && can_i watch "$RES" -n "$NS" "$AS"; }
writes_dep()  { can_i create deployments.apps -n "$NS" "$AS" && can_i patch deployments.apps -n "$NS" "$AS"; }
no_res_write(){ cannot_i create "$RES" -n "$NS" "$AS" && cannot_i delete "$RES" -n "$NS" "$AS"; }
no_other_ns() { cannot_i list "$RES" -n default "$AS" && cannot_i create deployments.apps -n default "$AS"; }
check "binding $OLD was deleted" old_gone
check "Role and RoleBinding $ROLE exist" role_and_binding
check "can list and watch $RES in $NS" reads_res
check "can create and patch deployments in $NS" writes_dep
check "cannot delete deployments" cannot_i delete deployments.apps -n "$NS" "$AS"
check "cannot create or delete $RES" no_res_write
check "cannot read secrets in $NS" cannot_i get secrets -n "$NS" "$AS"
check "nothing in other namespaces" no_other_ns
finish
