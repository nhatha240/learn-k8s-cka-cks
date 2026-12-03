#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k -n default create configmap release-config --from-literal=version="$VAL" --dry-run=client -o yaml | k apply -f - >/dev/null
k -n default delete configmap accident --ignore-not-found >/dev/null
on_node lab-upg-cp "mkdir -p /opt/etcd-backups && rm -f ${SNAP:?} && ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save $SNAP >/dev/null"
k -n default delete configmap release-config >/dev/null
k -n default create configmap accident --from-literal=oops=true >/dev/null
