#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
pv=$(k get pvc "$PVC" -n "$NS" -o jsonpath='{.spec.volumeName}' 2>/dev/null)
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
[[ -n $pv ]] && k delete pv "$pv" --ignore-not-found >/dev/null
k delete sc "$SC" --ignore-not-found >/dev/null
k annotate sc local-path storageclass.kubernetes.io/is-default-class=true --overwrite >/dev/null
# Retained local-path data stays on the node: remove it
for n in $(cluster_nodes_of lab-main); do on_node "$n" "rm -rf /opt/local-path-provisioner/*_${NS:?}_*"; done
true
