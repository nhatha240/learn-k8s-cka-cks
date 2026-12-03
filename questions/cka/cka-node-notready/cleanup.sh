#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node "$NODE" "if test -d $BACKUP; then cp -a $BACKUP/config.yaml /var/lib/kubelet/config.yaml; cp -a $BACKUP/kubelet.conf /etc/kubernetes/kubelet.conf; rm -rf ${BACKUP:?}; fi
  systemctl enable --now containerd; systemctl restart kubelet"
eventually 150 node_ready "$NODE" || { echo "node $NODE not Ready after cleanup" >&2; exit 1; }
