#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
for f in kube-scheduler kube-controller-manager; do
  on_node lab-main-cp "sed -i 's/--bind-address=0.0.0.0/--bind-address=127.0.0.1/' $MANI/$f.yaml
    grep -q -- '- --profiling=false' $MANI/$f.yaml || sed -i '/- --bind-address=/a\    - --profiling=false' $MANI/$f.yaml"
done
