#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
on_node "$NODE" "test -f $SRC && apparmor_parser -R $SRC 2>/dev/null; rm -f $SRC; rmdir /root/apparmor 2>/dev/null; true"
