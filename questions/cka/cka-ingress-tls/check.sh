#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
IP=$(k -n kube-system get svc cilium-ingress -o jsonpath='{.spec.clusterIP}')
check "Secret $SECRET is type kubernetes.io/tls" jp_eq kubernetes.io/tls secret "$SECRET" -n "$NS" -o jsonpath='{.type}'
cert_matches() { [[ "$(k -n "$NS" get secret "$SECRET" -o jsonpath='{.data.tls\.crt}' | base64 -d | openssl x509 -noout -fingerprint -sha256)" == "$(openssl x509 -in "$CERTDIR/$HOSTW.crt" -noout -fingerprint -sha256)" ]]; }
check "Secret holds the provided certificate" cert_matches
check "Ingress $APP has a TLS section for $HOST with $SECRET" jp_eq "$HOST/$SECRET" ingress "$APP" -n "$NS" -o jsonpath='{.spec.tls[0].hosts[0]}/{.spec.tls[0].secretName}'
served_cert_ok() {
  local served
  served=$(echo | openssl s_client -connect "$IP:443" -servername "$HOST" 2>/dev/null | openssl x509 -noout -fingerprint -sha256 2>/dev/null)
  grep -qF "$(openssl x509 -in "$CERTDIR/$HOSTW.crt" -noout -fingerprint -sha256 | cut -d= -f2)" <<<"$served"
}
check "https://$HOST presents the provided certificate" eventually 60 served_cert_ok
check "https://$HOST/any/path reaches $APP" eventually 30 body_is "secure-$APP" --cacert "$CERTDIR/$HOSTW.crt" --resolve "$HOST:443:$IP" "https://$HOST/any/path"
finish
