#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
since=$(on_node "$NODE" "date '+%Y-%m-%d %H:%M:%S'")
case $TOOL in wget) cmd="wget -q -T 1 -O /dev/null http://127.0.0.1:1/" ;; nc) cmd="nc -w 1 127.0.0.1 1" ;; nslookup) cmd="nslookup -timeout=1 lab.invalid 127.0.0.1" ;; esac
trigger() {
  k run "falco-probe-$LAB_SEED" -n "$NS" --image="$IMG_BUSYBOX" --restart=Never --rm -i --quiet \
    --overrides='{"spec":{"nodeName":"'"$NODE"'"}}' --command -- sh -c "sleep 2; $cmd; sleep 2" >/dev/null 2>&1
}
alert() { on_node "$NODE" "journalctl -u falco --since '$since' --no-pager -o cat" | grep -E "Warning.*$PREFIX user=[^ ]+ container=[0-9a-f]{12} proc=$TOOL cmdline=$TOOL"; }
no_host_alert() { on_node "$NODE" "$cmd >/dev/null 2>&1; sleep 3"; ! grep -q "container=host" <<<"$(alert)"; }
check "falco is running on $NODE" on_node "$NODE" "systemctl is-active --quiet falco"
check "rule '$RULE' is in falco_rules.local.yaml" on_node "$NODE" "grep -qF -- '- rule: $RULE' /etc/falco/falco_rules.local.yaml"
trigger
check "$TOOL in a container raises the alert with the required output" eventually 30 alert
check "$TOOL on the host itself does not raise it" no_host_alert
finish
