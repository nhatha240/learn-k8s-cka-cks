#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
answer_ok() { [[ "$(tr -d '[:space:]' <"$OUT" 2>/dev/null)" =~ ^$SVC(\.service)?$ ]]; }
port_closed() { [[ $(curl -s -o /dev/null -m 4 -w '%{http_code}' "http://$NODE:$PORT/") == 000 ]]; }
not_active() { ! on_node "$NODE" "systemctl is-active --quiet $SVC.service"; }
not_enabled() { ! on_node "$NODE" "systemctl is-enabled --quiet $SVC.service 2>/dev/null"; }
bin_gone() { on_node "$NODE" "test ! -e $BIN"; }
k8s_ok() { on_node "$NODE" "systemctl is-active --quiet kubelet && systemctl is-active --quiet containerd"; }
check "$OUT names the service" answer_ok
check "port $PORT on $NODE is closed" port_closed
check "$SVC.service is not running" not_active
check "$SVC.service will not start at boot" not_enabled
check "$BIN was deleted" bin_gone
check "kubelet and containerd still run" k8s_ok
finish
