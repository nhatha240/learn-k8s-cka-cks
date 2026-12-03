#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
API_URL="http://$API.$NS.svc.cluster.local:$PORT"
EXT_URL="http://web.$NS2.svc.cluster.local"
deny_all() {
  [[ "$(k get netpol "$DENY" -n "$NS" -o jsonpath='{.spec.podSelector}')" == "{}" ]] &&
  [[ "$(k get netpol "$DENY" -n "$NS" -o jsonpath='{.spec.policyTypes[*]}' | tr ' ' '\n' | sort | tr '\n' ' ')" == "Egress Ingress " ]]
}
dns_ok() {   # a throwaway pod in the namespace resolves a cluster name
  grep -q '^Name:' <<<"$(k run "dns-$(date +%s%N | tail -c 6)" -n "$NS" --labels=lab-probe=true --image="$IMG_BUSYBOX" \
    --restart=Never --rm -i --quiet --command -- nslookup kubernetes.default.svc.cluster.local 2>/dev/null)"
}
check "NetworkPolicy $DENY selects every pod, for Ingress and Egress" deny_all
check "NetworkPolicy $ALLOW exists" exists networkpolicy "$ALLOW" -n "$NS"
check "app=$FRONT reaches $API:$PORT" reachable_from "$NS" "app=$FRONT" "$API_URL"
check "other pods in $NS cannot reach $API" unreachable_from "$NS" "app=intruder" "$API_URL"
check "pods in $NS2 cannot reach $API" unreachable_from "$NS2" "app=$FRONT" "$API_URL"
check "app=$FRONT cannot reach $NS2 (egress denied)" unreachable_from "$NS" "app=$FRONT" "$EXT_URL"
check "pods in $NS can still resolve DNS" dns_ok
finish
