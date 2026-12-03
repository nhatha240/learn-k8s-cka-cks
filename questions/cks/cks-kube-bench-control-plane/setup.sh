#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node lab-main-cp "mkdir -p $BACKUP && for f in kube-scheduler kube-controller-manager; do test -f $BACKUP/\$f.yaml || cp -a $MANI/\$f.yaml $BACKUP/\$f.yaml; done"
# profiling defaults to true when the flag is absent
on_node lab-main-cp "sed -i '/- --profiling=/d' $MANI/kube-scheduler.yaml $MANI/kube-controller-manager.yaml"
[[ $MODE != controller-manager ]] && on_node lab-main-cp "sed -i 's/--bind-address=127.0.0.1/--bind-address=0.0.0.0/' $MANI/kube-scheduler.yaml"
[[ $MODE != scheduler ]] && on_node lab-main-cp "sed -i 's/--bind-address=127.0.0.1/--bind-address=0.0.0.0/' $MANI/kube-controller-manager.yaml"
listening_wide() { on_node lab-main-cp "ss -ltn | grep -qE '(\*|0\.0\.0\.0|\[::\]):$1 '"; }
[[ $MODE != controller-manager ]] && eventually 180 listening_wide 10259
[[ $MODE != scheduler ]] && eventually 180 listening_wide 10257
true
