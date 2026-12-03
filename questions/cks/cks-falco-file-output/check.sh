#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
trigger() {
  k run "falco-file-$LAB_SEED" -n "$NS" --image="$IMG_BUSYBOX" --restart=Never --rm -i --quiet \
    --overrides='{"spec":{"nodeName":"'"$NODE"'"}}' --command -- sh -c "sleep 2; cat /etc/shadow >/dev/null; sleep 2" >/dev/null 2>&1
}
json_alert() { on_node "$NODE" "test -s $FILE && tail -n 50 $FILE | jq -e -s 'map(select(.rule==\"Read sensitive file untrusted\" and (.output_fields[\"container.id\"] // \"host\") != \"host\")) | length > 0'"; }
prio_ok() { on_node "$NODE" "grep -qE '^priority:[[:space:]]*${PRIO}[[:space:]]*$' /etc/falco/falco.yaml"; }
check "falco is running on $NODE" on_node "$NODE" "systemctl is-active --quiet falco"
check "minimum priority is $PRIO" prio_ok
trigger
check "a JSON alert for the /etc/shadow read is in $FILE" eventually 30 json_alert
finish
