#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
API_URL="http://$API.$NS.svc.cluster.local:$PORT"
DECOY_URL="http://$DECOY.$NS.svc.cluster.local:9100"
check "NetworkPolicy $NP exists" exists networkpolicy "$NP" -n "$NS"
check "app=$CLIENT can reach $API:$PORT" reachable_from "$NS" "app=$CLIENT" "$API_URL"
if [[ $MODE == ingress ]]; then
  check "other pods cannot reach $API" unreachable_from "$NS" "app=intruder" "$API_URL"
  check "pods from another namespace cannot reach $API" unreachable_from default "app=$CLIENT" "$API_URL"
  check "$DECOY is not affected" reachable_from "$NS" "app=intruder" "$DECOY_URL"
else
  check "app=$CLIENT cannot reach $DECOY" unreachable_from "$NS" "app=$CLIENT" "$DECOY_URL"
  check "app=$CLIENT cannot reach the internet/API server" unreachable_from "$NS" "app=$CLIENT" "http://kubernetes.default.svc:443"
  check "other pods are not affected" reachable_from "$NS" "app=intruder" "$DECOY_URL"
fi
finish
