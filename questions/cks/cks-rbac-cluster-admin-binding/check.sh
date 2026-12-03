#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
read -r b1 b2 <<<"$BADSA"
bad="$b1"; [[ $MODE == two ]] && bad="$b1 $b2"
want=$(for sa in $bad; do echo "$NS:$sa"; done | sort)
answer_ok() { [[ "$(sed -e 's/[[:space:]]*$//' -e '/^$/d' "$OUT")" == "$want" ]]; }
check "$OUT lists the cluster-admin ServiceAccounts" answer_ok
for sa in $bad; do
  check "ClusterRoleBinding $NSW-$sa-access was deleted" missing clusterrolebinding "$NSW-$sa-access"
  check "$sa can no longer read secrets cluster-wide" cannot_i get secrets -A "--as=system:serviceaccount:$NS:$sa"
done
check "the view binding for $OKSA was kept" exists clusterrolebinding "$NSW-$OKSA-access"
[[ $MODE == one ]] && check "the edit binding for $b2 was kept" exists clusterrolebinding "$NSW-$b2-access"
finish
