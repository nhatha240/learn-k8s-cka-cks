#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node "$NODE" "cat >>/etc/falco/falco_rules.local.yaml <<'YAML'

- rule: $RULE
  desc: $TOOL started inside a container
  condition: spawned_process and container and proc.name = \"$TOOL\"
  output: \"$PREFIX user=%user.name container=%container.id proc=%proc.name cmdline=%proc.cmdline\"
  priority: WARNING
YAML
systemctl restart falco"
eventually 60 on_node "$NODE" "systemctl is-active --quiet falco"
sleep 5
