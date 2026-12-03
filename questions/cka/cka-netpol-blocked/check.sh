#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
URL="http://$DB.$NS:$PORT"
check "NetworkPolicy $NP exists" exists networkpolicy "$NP" -n "$NS"
check "default-deny and allow-dns are unchanged" jp_eq "allow-dns default-deny" networkpolicy -n "$NS" \
  -o jsonpath='{.items[?(@.metadata.name!="'"$NP"'")].metadata.name}'
check "default-deny still selects all Pods for Ingress+Egress" jp_eq "Ingress Egress" networkpolicy default-deny -n "$NS" -o jsonpath='{.spec.policyTypes[*]}'
check "app=$WEB reaches $DB:$PORT" reachable_from "$NS" "app=$WEB" "$URL"
check "other Pods still cannot reach $DB" unreachable_from "$NS" "app=other" "$URL"
check "app=$WEB still cannot reach the internet/API server" unreachable_from "$NS" "app=$WEB" "http://kubernetes.default.svc:443"
finish
