#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
R=(httproute "$ROUTE" -n "$NSAPP")
cond() { jp_eq True "${R[@]}" -o jsonpath="{.status.parents[0].conditions[?(@.type==\"$1\")].status}"; }
check "HTTPRoute $ROUTE exists in $NSAPP" exists "${R[@]}"
check "route parentRef is $NSGW/shared" jp_eq "$NSGW/shared" "${R[@]}" -o jsonpath='{.spec.parentRefs[0].namespace}/{.spec.parentRefs[0].name}'
check "route Accepted by the Gateway" eventually 30 cond Accepted
check "route ResolvedRefs (cross-namespace backend allowed)" eventually 30 cond ResolvedRefs
check "Gateway unchanged (still requires $LKEY=granted)" jp_eq granted gateway shared -n "$NSGW" -o jsonpath="{.spec.listeners[0].allowedRoutes.namespaces.selector.matchLabels.$LKEY}"
IP=$(k -n "$NSGW" get svc cilium-gateway-shared -o jsonpath='{.spec.clusterIP}' 2>/dev/null)
check "http://$HOST/ reaches api in $NSBACK" eventually 45 body_is "api-$W" -H "Host: $HOST" "http://$IP/some/path"
finish
