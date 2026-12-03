#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k -n "$NS" create deploy "$SVC" --image="$IMG_ECHO" --dry-run=client -o yaml -- /http-echo -listen=:5678 "-text=$SVC" | k apply -f - >/dev/null
k -n "$NS" expose deploy "$SVC" --port="$PORT" --target-port=5678 --dry-run=client -o yaml | k apply -f - >/dev/null
deploy_ready "$NS" "$SVC" 120s
mkdir -p "$BACKUP"
[[ -f $BACKUP/cm.json ]] || k -n kube-system get cm coredns -o json | jq '{data: .data}' >"$BACKUP/cm.json"
[[ -f $BACKUP/selector.json ]] || k -n kube-system get svc kube-dns -o json | jq '.spec.selector' >"$BACKUP/selector.json"
[[ -f $BACKUP/replicas ]] || k -n kube-system get deploy coredns -o jsonpath='{.spec.replicas}' >"$BACKUP/replicas"
case $FAULT in
  scaled-zero)  k -n kube-system scale deploy coredns --replicas=0 >/dev/null ;;
  svc-selector) k -n kube-system patch svc kube-dns -p '{"spec":{"selector":{"k8s-app":"kube-dns-v2"}}}' >/dev/null ;;
  corefile-zone|corefile-forward)
    cf=$(k -n kube-system get cm coredns -o jsonpath='{.data.Corefile}')
    if [[ $FAULT == corefile-zone ]]; then cf=${cf/kubernetes cluster.local/kubernetes cluster.lab}
    else cf=${cf/forward . \/etc\/resolv.conf/forward . 10.255.255.1}; cf=${cf/kubernetes cluster.local in-addr.arpa ip6.arpa \{/kubernetes cluster.local in-addr.arpa ip6.arpa \{
       endpoint https://10.255.255.2:6443}; fi
    k -n kube-system create cm coredns --from-literal=Corefile="$cf" --dry-run=client -o yaml | k apply -f - >/dev/null 2>&1
    k -n kube-system rollout restart deploy coredns >/dev/null ;;
esac
sleep 5
