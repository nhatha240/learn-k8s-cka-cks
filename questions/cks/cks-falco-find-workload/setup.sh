#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
falco_reset() {   # default falco.yaml + empty local rules (saved by cks-tools.sh), then (re)start
  on_node "$1" "cp -a /root/lab-backup/falco/falco.yaml /root/lab-backup/falco/falco_rules.local.yaml /etc/falco/ && systemctl restart falco"
  eventually 60 on_node "$1" "systemctl is-active --quiet falco"
}
lab_ns "$NS"
d=$(answer_dir); rm -f "$d/deployment.txt"
for n in lab-main-w1 lab-main-w2; do falco_reset "$n"; done
for dname in cart catalog reviews search; do
  if [[ $dname == "$BAD" ]]; then script="[ -e $FILE ] || echo 'lab:x:0:0' > $FILE; while true; do cat $FILE >/dev/null 2>&1; sleep 10; done"
  else script="while true; do cat /etc/hostname >/dev/null; sleep 10; done"; fi
  payload=$(printf '%s' "$script" | base64 -w0)
  k apply -n "$NS" -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $dname}
spec:
  replicas: 1
  selector: {matchLabels: {app: $dname}}
  template:
    metadata: {labels: {app: $dname}}
    spec:
      containers:
      - name: app
        image: $IMG_BUSYBOX
        env: [{name: PAYLOAD, value: "$payload"}]
        command: ["sh", "-c", "eval \"\$(echo \$PAYLOAD | base64 -d)\""]
YAML
done
for dname in cart catalog reviews search; do deploy_ready "$NS" "$dname" 120s; done
