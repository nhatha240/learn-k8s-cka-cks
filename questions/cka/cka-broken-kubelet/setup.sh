#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node "$NODE" "mkdir -p $BACKUP && { test -f $BACKUP/10-kubeadm.conf || cp -a $DROPIN $BACKUP/10-kubeadm.conf; } && { test -f $BACKUP/config.yaml || cp -a /var/lib/kubelet/config.yaml $BACKUP/config.yaml; }"
case $FAULT in
  disabled)    on_node "$NODE" "systemctl disable --now kubelet" ;;
  config-path) on_node "$NODE" "sed -i 's#--config=/var/lib/kubelet/config.yaml#--config=/var/lib/kubelet/config.yml#' $DROPIN && systemctl daemon-reload && systemctl restart kubelet" ;;
  ca-path)     on_node "$NODE" "sed -i 's#clientCAFile: /etc/kubernetes/pki/ca.crt#clientCAFile: /etc/kubernetes/pki/ca-bundle.crt#' /var/lib/kubelet/config.yaml && systemctl restart kubelet" ;;
  binary-path) on_node "$NODE" "sed -i 's#^ExecStart=/usr/bin/kubelet#ExecStart=/usr/local/bin/kubelet#' $DROPIN && systemctl daemon-reload && systemctl restart kubelet" ;;
esac
true
