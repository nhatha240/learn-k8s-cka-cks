#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
check "CoreDNS pods are Ready" eventually 60 pods_ready kube-system k8s-app=kube-dns 5s
check "kube-dns Service has endpoints" eventually 30 jp_match '[0-9]' endpointslices -n kube-system -l kubernetes.io/service-name=kube-dns \
  -o jsonpath='{.items[*].endpoints[?(@.conditions.ready==true)].addresses[*]}'
check "a Pod can reach $SVC.$NS.svc.cluster.local by name" eventually 60 reachable_from "$NS" app=dns-probe "http://$SVC.$NS.svc.cluster.local:$PORT"
check "a Pod can reach kubernetes.default by short name" reachable_from default app=dns-probe "http://kubernetes.default:443"
check "kube-dns Service still exists" exists svc kube-dns -n kube-system
finish
