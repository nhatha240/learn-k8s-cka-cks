#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
on_node "$NODE" "rm -f $DEST/$PROFILE $SRC; rmdir /root/seccomp 2>/dev/null; true"
