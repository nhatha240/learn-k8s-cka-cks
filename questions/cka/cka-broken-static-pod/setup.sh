#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
on_node lab-main-cp "mkdir -p $BACKUP && { test -f $BACKUP/kube-scheduler.yaml || cp -a $MANIFEST $BACKUP/kube-scheduler.yaml; }"
case $FAULT in
  image)      on_node lab-main-cp "sed -i -E 's#(image: .*/kube-scheduler:v[0-9.]+)\$#\\1-lab#' $MANIFEST" ;;
  kubeconfig) on_node lab-main-cp "sed -i 's#--kubeconfig=/etc/kubernetes/scheduler.conf#--kubeconfig=/etc/kubernetes/scheduler.config#' $MANIFEST" ;;
  command)    on_node lab-main-cp "sed -i 's#^    - kube-scheduler\$#    - kube-schedular#' $MANIFEST" ;;
  config-flag) on_node lab-main-cp "grep -q -- '--config=' $MANIFEST || sed -i 's#^    - --bind-address=127.0.0.1\$#    - --bind-address=127.0.0.1\n    - --config=/etc/kubernetes/scheduler-config.yaml#' $MANIFEST" ;;
esac
# wait until the running scheduler is gone (static pod replaced by the broken one)
on_node lab-main-cp "for i in \$(seq 60); do [ \"\$(crictl ps --name '^kube-scheduler\$' --state running -q | wc -l)\" = 0 ] && exit 0; sleep 2; done; exit 0"
sleep 5
k -n "$NS" create deploy "$APP" --image="$IMG_NGINX" --replicas=2 --dry-run=client -o yaml | k apply -f - >/dev/null
