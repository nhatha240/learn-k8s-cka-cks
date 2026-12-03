#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node "$NODE" "if test -d $BACKUP; then cp -a $BACKUP/10-kubeadm.conf $DROPIN; cp -a $BACKUP/config.yaml /var/lib/kubelet/config.yaml; rm -rf ${BACKUP:?}; fi
  systemctl daemon-reload; systemctl enable --now kubelet; systemctl restart kubelet"
eventually 120 node_ready "$NODE" || { echo "node $NODE not Ready after cleanup" >&2; exit 1; }
