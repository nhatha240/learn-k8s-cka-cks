#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
IP=$(k -n "$NS" get svc "cilium-gateway-$GW" -o jsonpath='{.spec.clusterIP}' 2>/dev/null)
H=(-H "Host: $HOST")
check "HTTPRoute $ROUTE attached to $GW" jp_match "$GW" httproute "$ROUTE" -n "$NS" -o jsonpath='{.spec.parentRefs[*].name}'
check "route accepted by the gateway" eventually 20 jp_match True httproute "$ROUTE" -n "$NS" \
  -o jsonpath='{.status.parents[*].conditions[?(@.type=="Accepted")].status}'
check "$PFX goes to app-stable" eventually 30 body_is app-stable "${H[@]}" "http://$IP$PFX/x"
check "$HDR: $HVAL goes to app-canary (any path)" eventually 30 body_is app-canary "${H[@]}" -H "$HDR: $HVAL" "http://$IP/anything"
check "$HDR: $HVAL on $PFX also goes to app-canary" body_is app-canary "${H[@]}" -H "$HDR: $HVAL" "http://$IP$PFX"
check "unmatched path returns 404" code_is 404 "${H[@]}" "http://$IP/unmatched"
finish
