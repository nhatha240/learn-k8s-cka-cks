#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
echo "$SVC.service" >"$OUT"
on_node "$NODE" "systemctl disable --now $SVC.service; rm -f $BIN"
