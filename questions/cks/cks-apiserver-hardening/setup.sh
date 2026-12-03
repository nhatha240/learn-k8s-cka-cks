#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node lab-main-cp "mkdir -p $BACKUP && { test -f $BACKUP/kube-apiserver.yaml || cp -a $MANIFEST $BACKUP/kube-apiserver.yaml; }"
[[ $FAULT != noderestriction ]] && on_node lab-main-cp "sed -i 's/--authorization-mode=Node,RBAC$/--authorization-mode=Node,RBAC,AlwaysAllow/' $MANIFEST"
[[ $FAULT != alwaysallow ]] && on_node lab-main-cp "sed -i 's/--enable-admission-plugins=NodeRestriction$/--enable-admission-plugins=ServiceAccount/' $MANIFEST"
on_node lab-main-cp "sed -i '/- --profiling=/d' $MANIFEST"
api_args() { pgrep -af '^kube-apiserver '; }
applied() { [[ $(k get --raw /readyz --request-timeout=5s 2>/dev/null) == ok ]] && case $FAULT in
  noderestriction) ! grep -q NodeRestriction <<<"$(api_args)" ;;
  *) grep -q -- 'AlwaysAllow' <<<"$(api_args)" ;; esac; }
eventually 300 applied
