#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
case $FAULT in
  cni-config) on_node "$NODE" "mkdir -p /root/lab-backup/$LAB_QID && mv /etc/cni/net.d/10-calico.conflist /root/lab-backup/$LAB_QID/ 2>/dev/null; true" ;;
  cni-binary) on_node "$NODE" "mkdir -p /root/lab-backup/$LAB_QID && mv /opt/cni/bin/calico /root/lab-backup/$LAB_QID/ 2>/dev/null; true" ;;
  calico-image)
    img=$(k -n kube-system get ds calico-node -o jsonpath='{.spec.template.spec.containers[0].image}')
    on_node lab-upg-cp "mkdir -p /root/lab-backup/$LAB_QID && echo '$img' >/root/lab-backup/$LAB_QID/image"
    # OnDelete: only the Pod we delete (on $NODE) picks up the broken image
    k -n kube-system patch ds calico-node --type=merge -p '{"spec":{"updateStrategy":{"type":"OnDelete","rollingUpdate":null}}}' >/dev/null
    k -n kube-system set image ds/calico-node "calico-node=${img%:*}:v0.0.0-lab" >/dev/null
    k -n kube-system delete pod -l k8s-app=calico-node --field-selector "spec.nodeName=$NODE" --wait=false >/dev/null ;;
esac
