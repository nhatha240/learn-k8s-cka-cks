#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
d=$(answer_dir); rm -f "$d/deployments.txt"
mk() {   # mk <name> <pod-spec-extra> <container-securityContext>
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
      $2
      containers: [{name: main, image: $IMG_BUSYBOX, command: ["sleep", "infinity"], securityContext: $3}]
YAML
}
names=(ledger metrics-proxy node-agent report-gen sidecar-injector)
read -r k1 k2 <<<"$KINDS"
i=0
for n in "${names[@]}"; do
  kind=""; [[ $i == $((LAB_SEED % 5)) ]] && kind=$k1; [[ $i == $(((LAB_SEED + 2) % 5)) ]] && kind=$k2
  case $kind in
    privileged)  mk "$n" "hostPID: false" "{privileged: true}" ;;
    hostpid)     mk "$n" "hostPID: true" "{}" ;;
    hostnetwork) mk "$n" "hostNetwork: true" "{}" ;;
    hostipc)     mk "$n" "hostIPC: true" "{}" ;;
    *)           mk "$n" "hostPID: false" "{allowPrivilegeEscalation: false}" ;;
  esac
  i=$((i+1))
done
for n in "${names[@]}"; do deploy_ready "$NS" "$n" 120s; done
