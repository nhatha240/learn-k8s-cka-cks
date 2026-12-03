#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
cd "$DIR" || exit 1
for b in kubeadm kubectl kubelet; do grep " $b\$" release.sha512 | sha512sum -c --quiet - 2>/dev/null || rm -f "$b"; done
