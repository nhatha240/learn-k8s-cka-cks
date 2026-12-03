#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node lab-main-cp "
  sed -i -E 's#(image: .*/kube-scheduler:v[0-9.]+)-lab\$#\\1#' $MANIFEST
  sed -i 's#--kubeconfig=/etc/kubernetes/scheduler.config#--kubeconfig=/etc/kubernetes/scheduler.conf#' $MANIFEST
  sed -i 's#^    - kube-schedular\$#    - kube-scheduler#' $MANIFEST
  sed -i '/--config=\/etc\/kubernetes\/scheduler-config.yaml/d' $MANIFEST"
