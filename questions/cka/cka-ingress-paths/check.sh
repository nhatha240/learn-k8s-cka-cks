#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
IP=$(k -n kube-system get svc cilium-ingress -o jsonpath='{.spec.clusterIP}')
H=(-H "Host: $HOST")
check "Ingress $ING exists with class cilium" jp_eq cilium ingress "$ING" -n "$NS" -o jsonpath='{.spec.ingressClassName}'
check "$HOST$P1 is served by $S1" eventually 30 body_is "served-by-$S1" "${H[@]}" "http://$IP$P1"
check "$HOST$P2/x is served by $S2" eventually 30 body_is "served-by-$S2" "${H[@]}" "http://$IP$P2/x"
check "other paths are not routed" code_is 404 "${H[@]}" "http://$IP/not-routed"
check "other hosts are not routed to $S1" not body_is "served-by-$S1" -H "Host: other.lab.local" "http://$IP$P1"
finish
