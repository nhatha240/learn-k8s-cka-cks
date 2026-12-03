#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
if [[ $MODE == write ]]; then rule='  deny /** w,'; else rule='  deny network,'; fi
on_node "$NODE" "mkdir -p /root/apparmor && cat >$SRC <<APP
#include <tunables/global>

profile $PROFILE flags=(attach_disconnected,mediate_deleted) {
  #include <abstractions/base>
  file,
  network,
$rule
}
APP
apparmor_parser -R $SRC 2>/dev/null || true"
