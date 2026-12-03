#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node lab-main-cp "
  sed -i 's#--kubeconfig=/etc/kubernetes/controller-manager.config#--kubeconfig=/etc/kubernetes/controller-manager.conf#' $MANIFEST
  sed -i 's#--cluster-signing-cert-file=/etc/kubernetes/pki/ca-signing.crt#--cluster-signing-cert-file=/etc/kubernetes/pki/ca.crt#' $MANIFEST
  sed -i 's#^    - kube-controller-manger\$#    - kube-controller-manager#' $MANIFEST
  sed -i -E 's#(image: .*/kube-controller-manager:v[0-9.]+)-rc\\.9\$#\\1#' $MANIFEST"
