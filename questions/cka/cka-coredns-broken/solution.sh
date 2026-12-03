#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
case $FAULT in
  scaled-zero)  k -n kube-system scale deploy coredns --replicas=2 ;;
  svc-selector) k -n kube-system patch svc kube-dns -p '{"spec":{"selector":{"k8s-app":"kube-dns"}}}' ;;
  corefile-zone|corefile-forward)
    cf=$(k -n kube-system get cm coredns -o jsonpath='{.data.Corefile}')
    cf=${cf/kubernetes cluster.lab/kubernetes cluster.local}
    cf=${cf/forward . 10.255.255.1/forward . \/etc\/resolv.conf}
    cf=$(printf '%s\n' "$cf" | grep -v 'endpoint https://10.255.255.2:6443')
    k -n kube-system create cm coredns --from-literal=Corefile="$cf" --dry-run=client -o yaml | k apply -f - 2>/dev/null
    k -n kube-system rollout restart deploy coredns
    k -n kube-system rollout status deploy coredns --timeout=120s ;;
esac
