#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k apply -f - <<YAML
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata: {name: $USERN}
spec:
  request: $(base64 -w0 <"$CERTDIR/$USERN.csr")
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 86400
  usages: [client auth]
YAML
k certificate approve "$USERN"
sleep 3
k get csr "$USERN" -o jsonpath='{.status.certificate}' | base64 -d >"$CERTDIR/$USERN.crt"
k -n "$NS" create role "$USERN-reader" --verb=get,list,watch --resource="$RES"
k -n "$NS" create rolebinding "$USERN-reader" --role="$USERN-reader" --user="$USERN"
