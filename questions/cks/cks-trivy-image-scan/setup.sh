#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
read -r o1 o2 <<<"$OLD"
img() { echo "${!1}"; }
mk() {   # mk <name> <image> [command...]
  local n=$1 i=$2; shift 2
  local cmd=""; [[ $# -gt 0 ]] && cmd="command: [$(printf '"%s",' "$@" | sed 's/,$//')]"
  k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $n}
spec:
  replicas: 1
  selector: {matchLabels: {app: $n}}
  template:
    metadata: {labels: {app: $n}}
    spec:
      containers: [{name: main, image: $i, $cmd}]
YAML
}
mk web "$(img "$o1")"
mk proxy "$IMG_NGINX"
mk cache "$(img "$o2")"
mk toolbox "$IMG_BUSYBOX" sleep infinity
mk fetcher "$IMG_CURL" sleep infinity
for d in web proxy cache toolbox fetcher; do deploy_ready "$NS" "$d" 180s; done
