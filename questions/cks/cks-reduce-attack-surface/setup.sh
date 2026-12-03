#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
d=$(answer_dir); rm -f "$d/service.txt"
on_node "$NODE" "cat >$BIN <<SH
#!/bin/sh
# vendor agent (unmaintained)
exec python3 -m http.server --bind 0.0.0.0 --directory /var/empty $PORT
SH
chmod 0755 $BIN; mkdir -p /var/empty
cat >/etc/systemd/system/$SVC.service <<UNIT
[Unit]
Description=$SVC
After=network-online.target
[Service]
ExecStart=$BIN
Restart=always
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload && systemctl enable --now $SVC.service"
listening() { on_node "$NODE" "ss -ltn | grep -q ':$PORT '"; }
eventually 30 listening
