#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k delete pod "$POD" -n default --ignore-not-found --wait=false >/dev/null
if on_node lab-upg-cp "test -f /root/lab-backup/$LAB_QID/image"; then
  img=$(on_node lab-upg-cp "cat /root/lab-backup/$LAB_QID/image")
  k -n kube-system set image ds/calico-node "calico-node=$img" >/dev/null
  on_node lab-upg-cp "rm -rf /root/lab-backup/$LAB_QID"
fi
k -n kube-system patch ds calico-node --type=merge -p '{"spec":{"updateStrategy":{"type":"RollingUpdate","rollingUpdate":{"maxUnavailable":1}}}}' >/dev/null
on_node "$NODE" "d=/root/lab-backup/$LAB_QID; test -f \$d/10-calico.conflist && mv \$d/10-calico.conflist /etc/cni/net.d/; test -f \$d/calico && mv \$d/calico /opt/cni/bin/; rm -rf \$d; true"
k -n kube-system delete pod -l k8s-app=calico-node --field-selector "spec.nodeName=$NODE" >/dev/null
k -n kube-system rollout status ds/calico-node --timeout=180s >/dev/null
