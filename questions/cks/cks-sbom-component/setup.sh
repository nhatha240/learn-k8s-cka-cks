#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
sudo rm -rf "${DIR:?}"; sudo mkdir -p "$DIR" && sudo chown ubuntu:ubuntu "$DIR"
mk() {   # mk <name> <image> [command]
  local cmd=""; [[ -n ${3:-} ]] && cmd=", command: [sh, -c, \"$3\"]"
  k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $1}
spec:
  replicas: 1
  selector: {matchLabels: {app: $1}}
  template:
    metadata: {labels: {app: $1}}
    spec:
      containers: [{name: main, image: $2$cmd}]
YAML
}
mk frontend "$IMG_NGINX"
mk fetcher "$IMG_CURL" "sleep infinity"
mk legacy "$IMG_OLD_HTTPD"
for d in frontend fetcher legacy; do deploy_ready "$NS" "$d" 180s; done
