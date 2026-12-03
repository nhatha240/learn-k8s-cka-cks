#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node "$NODE" "mkdir -p $(dirname "$FILE")
  sed -i 's/^json_output: false/json_output: true/' /etc/falco/falco.yaml
  sed -i 's/^priority: .*/priority: $PRIO/' /etc/falco/falco.yaml
  sed -i '/^file_output:/,/^[a-z]/{s/^  enabled: false/  enabled: true/;s#^  filename: .*#  filename: $FILE#}' /etc/falco/falco.yaml
  systemctl restart falco"
eventually 60 on_node "$NODE" "systemctl is-active --quiet falco"
sleep 5
