#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node lab-main-cp "
  sed -i 's/--authorization-mode=.*/--authorization-mode=Node,RBAC/' $MANIFEST
  sed -i 's/--enable-admission-plugins=ServiceAccount$/--enable-admission-plugins=NodeRestriction/' $MANIFEST
  grep -q -- '- --profiling=false' $MANIFEST || sed -i '/- --authorization-mode=/a\    - --profiling=false' $MANIFEST"
api_up() { [[ $(k get --raw /readyz --request-timeout=5s 2>/dev/null) == ok ]] && grep -q -- '--profiling=false' <<<"$(pgrep -af '^kube-apiserver ')"; }
eventually 300 api_up
