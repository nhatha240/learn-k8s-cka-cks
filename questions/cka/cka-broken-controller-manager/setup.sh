#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
on_node lab-main-cp "mkdir -p $BACKUP && { test -f $BACKUP/kcm.yaml || cp -a $MANIFEST $BACKUP/kcm.yaml; }"
case $FAULT in
  kubeconfig)   on_node lab-main-cp "sed -i 's#^    - --kubeconfig=/etc/kubernetes/controller-manager.conf\$#    - --kubeconfig=/etc/kubernetes/controller-manager.config#' $MANIFEST" ;;
  signing-cert) on_node lab-main-cp "sed -i 's#--cluster-signing-cert-file=/etc/kubernetes/pki/ca.crt#--cluster-signing-cert-file=/etc/kubernetes/pki/ca-signing.crt#' $MANIFEST" ;;
  command)      on_node lab-main-cp "sed -i 's#^    - kube-controller-manager\$#    - kube-controller-manger#' $MANIFEST" ;;
  image)        on_node lab-main-cp "sed -i -E 's#(image: .*/kube-controller-manager):v([0-9.]+)\$#\\1:v\\2-rc.9#' $MANIFEST" ;;
esac
on_node lab-main-cp "for i in \$(seq 60); do [ \"\$(crictl ps --name '^kube-controller-manager\$' --state running -q | wc -l)\" = 0 ] && exit 0; sleep 2; done; exit 0"
sleep 5
k -n "$NS" create deploy "$APP" --image="$IMG_NGINX" --replicas=2 --dry-run=client -o yaml | k apply -f - >/dev/null
