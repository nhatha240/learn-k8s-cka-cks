#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
api_up() { [[ "$(k get --raw /readyz --request-timeout=5s 2>/dev/null)" == ok ]]; }
check "API server of lab-upgrade is healthy" eventually 120 api_up
check "ConfigMap release-config restored with version=$VAL" eventually 30 jp_eq "$VAL" configmap release-config -n default -o jsonpath='{.data.version}'
check "ConfigMap accident is gone" missing configmap accident -n default
check "etcd uses data dir $DATADIR" on_node lab-upg-cp "grep -q 'path: $DATADIR\$' /etc/kubernetes/manifests/etcd.yaml && test -d $DATADIR/member"
check "etcd static pod is Ready" eventually 60 pods_ready kube-system component=etcd 5s
finish
