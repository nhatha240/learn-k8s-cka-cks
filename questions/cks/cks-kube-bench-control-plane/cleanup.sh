#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node lab-main-cp "if test -d $BACKUP; then for f in kube-scheduler kube-controller-manager; do test -f $BACKUP/\$f.yaml && cp -a $BACKUP/\$f.yaml $MANI/\$f.yaml; done; rm -rf ${BACKUP:?}; fi"
local_ok() { [[ $(curl -sk -m 4 "https://127.0.0.1:$1/healthz") == ok ]]; }
if ! { eventually 240 local_ok 10259 && eventually 240 local_ok 10257; }; then echo "control plane not healthy after cleanup" >&2; exit 1; fi
