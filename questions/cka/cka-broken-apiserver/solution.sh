#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node lab-upg-cp "
  sed -i 's#--etcd-servers=https://127.0.0.1:2380#--etcd-servers=https://127.0.0.1:2379#' $MANIFEST
  sed -i 's#--tls-cert-file=/etc/kubernetes/pki/api-server.crt#--tls-cert-file=/etc/kubernetes/pki/apiserver.crt#' $MANIFEST
  sed -i 's#,PodSecurityPolicy##' $MANIFEST
  sed -i 's#--service-cluster-ip-range=10.96.0.0/33#--service-cluster-ip-range=$SERVICE_CIDR#' $MANIFEST"
