#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node "$NODE" "
  systemctl enable --now containerd
  sed -i 's#^containerRuntimeEndpoint: .*#containerRuntimeEndpoint: unix:///var/run/containerd/containerd.sock#' /var/lib/kubelet/config.yaml
  sed -i -E 's#(server: https://[0-9.]+):6444#\\1:6443#' /etc/kubernetes/kubelet.conf
  systemctl restart kubelet"
