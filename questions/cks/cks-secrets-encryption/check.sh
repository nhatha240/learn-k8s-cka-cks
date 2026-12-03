#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
etcd_val() {   # first bytes of the raw etcd value of a secret
  on_node lab-main-cp "ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt \
    --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key \
    get /registry/secrets/$1/$2 --print-value-only | head -c 60"
}
encrypted() { grep -q "^k8s:enc:$MODE:v1:$KEYNAME:" <<<"$(etcd_val "$1" "$2")"; }
api_up() { [[ $(k get --raw /readyz --request-timeout=5s 2>/dev/null) == ok ]]; }
flag_set() { grep -q -- "--encryption-provider-config=$ENC" <<<"$(pgrep -af '^kube-apiserver ')"; }
identity_last() { on_node lab-main-cp "grep -E '^[[:space:]]*-[[:space:]]*(identity|aescbc|secretbox|aesgcm|kms)' $ENC | tail -1 | grep -q identity"; }
new_encrypted() { local n="lab-probe-$LAB_SEED"; k create secret generic "$n" -n "$NS" --from-literal=a=b >/dev/null 2>&1; encrypted "$NS" "$n"; local r=$?; k delete secret "$n" -n "$NS" >/dev/null 2>&1; return $r; }
still_readable() { [[ $(k get secret "$SEC" -n "$NS" -o jsonpath='{.data.value}' | base64 -d) == "plain-$LAB_SEED" ]]; }
check "API server is healthy" eventually 240 api_up
check "kube-apiserver runs with --encryption-provider-config=$ENC" eventually 60 flag_set
check "identity is the last provider in $ENC" identity_last
check "a new Secret is stored as k8s:enc:$MODE:v1:$KEYNAME" new_encrypted
check "existing Secret $SEC is stored encrypted" encrypted "$NS" "$SEC"
check "$SEC is still readable through the API" still_readable
finish
