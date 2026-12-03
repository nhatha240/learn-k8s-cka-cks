#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node lab-upg-cp "
  etcdutl snapshot restore $SNAP --data-dir $DATADIR
  sed -i 's#path: /var/lib/etcd\$#path: $DATADIR#' /etc/kubernetes/manifests/etcd.yaml"
api_up() { [[ "$(k get --raw /readyz --request-timeout=5s 2>/dev/null)" == ok ]]; }
eventually 240 api_up
