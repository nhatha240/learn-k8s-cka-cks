#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
# What a candidate does: journalctl -u kubelet -n 50, read the error, fix the file.
on_node "$NODE" "
  sed -i 's#--config=/var/lib/kubelet/config.yml\b#--config=/var/lib/kubelet/config.yaml#' $DROPIN
  sed -i 's#^ExecStart=/usr/local/bin/kubelet#ExecStart=/usr/bin/kubelet#' $DROPIN
  sed -i 's#clientCAFile: /etc/kubernetes/pki/ca-bundle.crt#clientCAFile: /etc/kubernetes/pki/ca.crt#' /var/lib/kubelet/config.yaml
  systemctl daemon-reload
  systemctl enable --now kubelet
  systemctl restart kubelet"
