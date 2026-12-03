#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
C=(csr "$USERN")
check "CSR $USERN uses signer kubernetes.io/kube-apiserver-client" jp_eq kubernetes.io/kube-apiserver-client "${C[@]}" -o jsonpath='{.spec.signerName}'
check "CSR has usage 'client auth'" jp_match 'client auth' "${C[@]}" -o jsonpath='{.spec.usages[*]}'
check "CSR requested 24h (86400s)" jp_eq 86400 "${C[@]}" -o jsonpath='{.spec.expirationSeconds}'
check "CSR is Approved and issued" jp_match 'Approved' "${C[@]}" -o jsonpath='{.status.conditions[*].type}'
cert_ok() {
  grep -q "CN *= *$USERN" <<<"$(openssl x509 -in "$CERTDIR/$USERN.crt" -noout -subject 2>/dev/null)" &&
  openssl verify -CAfile /etc/kubernetes/pki/ca.crt "$CERTDIR/$USERN.crt" >/dev/null 2>&1
}
check "$CERTDIR/$USERN.crt is signed by the cluster CA for CN=$USERN" cert_ok
check "Role $USERN-reader exists" exists role "$USERN-reader" -n "$NS"
check "RoleBinding $USERN-reader exists" exists rolebinding "$USERN-reader" -n "$NS"
for v in get list watch; do check "$USERN can $v $RES in $NS" can_i "$v" "$RES" -n "$NS" --as="$USERN"; done
check "$USERN cannot delete $RES" cannot_i delete "$RES" -n "$NS" --as="$USERN"
check "$USERN has no access in default" cannot_i list "$RES" -n default --as="$USERN"
real_login() {
  local server; server=$(kubectl config view -o jsonpath="{.clusters[?(@.name==\"$LAB_CONTEXT\")].cluster.server}")
  kubectl --kubeconfig=/dev/null --server="$server" --certificate-authority=/etc/kubernetes/pki/ca.crt \
    --client-certificate="$CERTDIR/$USERN.crt" --client-key="$CERTDIR/$USERN.key" get "$RES" -n "$NS" >/dev/null
}
check "the key + certificate really authenticate as $USERN" real_login
finish
