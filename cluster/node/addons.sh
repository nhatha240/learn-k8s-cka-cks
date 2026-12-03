#!/usr/bin/env bash
# Runs INSIDE the lab-main CP as root after all nodes joined: metrics-server + local-path.
set -euo pipefail
[[ $(hostname) == lab-main-cp ]] || { echo "refusing: addons.sh runs on lab-main-cp only" >&2; exit 1; }
# shellcheck source=../../versions.env
. /opt/lab/versions.env
export KUBECONFIG=/etc/kubernetes/admin.conf
fetch() { curl -fsSL --retry 5 --retry-delay 3 -o "$2" "$1"; echo "$3  $2" | sha256sum -c --quiet - || { echo "checksum mismatch: $1" >&2; exit 1; }; }

fetch "https://github.com/kubernetes-sigs/metrics-server/releases/download/v$METRICS_SERVER_VERSION/components.yaml" \
  /tmp/ms.yaml "$METRICS_SERVER_SHA256"
kubectl apply -f /tmp/ms.yaml >/dev/null
# kubelet serving certs are self-signed in this lab
kubectl -n kube-system get deploy metrics-server -o json | jq -e '.spec.template.spec.containers[0].args | index("--kubelet-insecure-tls")' >/dev/null || \
  kubectl -n kube-system patch deploy metrics-server --type=json \
    -p '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]' >/dev/null

fetch "https://raw.githubusercontent.com/rancher/local-path-provisioner/v$LOCAL_PATH_VERSION/deploy/local-path-storage.yaml" \
  /tmp/lp.yaml "$LOCAL_PATH_SHA256"
kubectl apply -f /tmp/lp.yaml >/dev/null
kubectl annotate sc local-path storageclass.kubernetes.io/is-default-class=true --overwrite >/dev/null
echo "addons done"
