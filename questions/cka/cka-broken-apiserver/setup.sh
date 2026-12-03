#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node lab-upg-cp "mkdir -p $BACKUP && { test -f $BACKUP/kube-apiserver.yaml || cp -a $MANIFEST $BACKUP/kube-apiserver.yaml; }"
case $FAULT in
  etcd-port)        on_node lab-upg-cp "sed -i 's#--etcd-servers=https://127.0.0.1:2379#--etcd-servers=https://127.0.0.1:2380#' $MANIFEST" ;;
  tls-cert)         on_node lab-upg-cp "sed -i 's#--tls-cert-file=/etc/kubernetes/pki/apiserver.crt#--tls-cert-file=/etc/kubernetes/pki/api-server.crt#' $MANIFEST" ;;
  admission-plugin) on_node lab-upg-cp "sed -i 's#--enable-admission-plugins=NodeRestriction#--enable-admission-plugins=NodeRestriction,PodSecurityPolicy#' $MANIFEST" ;;
  service-cidr)     on_node lab-upg-cp "sed -i 's#--service-cluster-ip-range=[0-9./]*#--service-cluster-ip-range=10.96.0.0/33#' $MANIFEST" ;;
esac
api_down() { ! k get --raw /readyz --request-timeout=5s >/dev/null 2>&1; }
eventually 120 api_down || true
