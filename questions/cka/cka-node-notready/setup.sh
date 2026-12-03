#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node "$NODE" "mkdir -p $BACKUP; test -f $BACKUP/config.yaml || cp -a /var/lib/kubelet/config.yaml $BACKUP/; test -f $BACKUP/kubelet.conf || cp -a /etc/kubernetes/kubelet.conf $BACKUP/"
case $FAULT in
  containerd-stopped)  on_node "$NODE" "systemctl disable --now containerd" ;;
  runtime-endpoint)    on_node "$NODE" "sed -i 's#^containerRuntimeEndpoint: .*#containerRuntimeEndpoint: unix:///run/containerd/containerd-v2.sock#' /var/lib/kubelet/config.yaml && systemctl restart kubelet" ;;
  kubelet-server-port) on_node "$NODE" "sed -i -E 's#(server: https://[0-9.]+):6443#\\1:6444#' /etc/kubernetes/kubelet.conf && systemctl restart kubelet" ;;
esac
# make the symptom visible before the candidate starts
eventually 150 not node_ready "$NODE" || true
