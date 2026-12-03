#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
IP=$(k -n "$NS" get svc "cilium-gateway-$GW" -o jsonpath='{.spec.clusterIP}' 2>/dev/null)
fp() { openssl x509 -noout -fingerprint -sha256; }
cert_matches() { [[ "$(k -n "$NS" get secret "$SECRET" -o jsonpath='{.data.tls\.crt}' | base64 -d | fp)" == "$(fp <"$CERTDIR/tls.crt")" ]]; }
https_ok() { body_is "secure-$APP" --cacert "$CERTDIR/tls.crt" --resolve "$HOST:443:$IP" "https://$HOST/any/path"; }
no_plain_http() { [[ -n $IP ]] && [[ $(curl -s -o /dev/null -m 4 -w '%{http_code}' -H "Host: $HOST" "http://$IP/") == 000 ]]; }
only_https() { [[ "$(k -n "$NS" get gateway "$GW" -o jsonpath='{range .spec.listeners[*]}{.protocol}/{.port}/{.hostname} {end}')" == "HTTPS/443/$HOST " ]]; }
check "Secret $SECRET is type kubernetes.io/tls" jp_eq kubernetes.io/tls secret "$SECRET" -n "$NS" -o jsonpath='{.type}'
check "Secret holds the provided certificate" cert_matches
check "Gateway $GW has exactly one listener: HTTPS/443 for $HOST" only_https
check "HTTPRoute $ROUTE is accepted" eventually 30 jp_match True httproute "$ROUTE" -n "$NS" \
  -o jsonpath='{.status.parents[*].conditions[?(@.type=="Accepted")].status}'
check "https://$HOST/ answers through the Gateway with the provided certificate" eventually 60 https_ok
check "no plain HTTP on port 80" no_plain_http
finish
