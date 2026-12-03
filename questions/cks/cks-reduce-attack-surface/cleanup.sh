#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node "$NODE" "systemctl disable --now $SVC.service 2>/dev/null; systemctl unmask $SVC.service 2>/dev/null; rm -f /etc/systemd/system/$SVC.service $BIN; systemctl daemon-reload; systemctl reset-failed 2>/dev/null; true"
rm -f "$OUT"
