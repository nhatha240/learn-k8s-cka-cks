#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
sudo rm -f "$LOG"; sudo rmdir /var/log/lab-audit 2>/dev/null; rm -f "$OUT"
true
