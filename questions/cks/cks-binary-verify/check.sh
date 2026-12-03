#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
read -r b1 b2 <<<"$BAD"
bad=" $b1 "; [[ $MODE == two ]] && bad="$bad$b2 "
intact() { ( cd "$DIR" && grep " $1\$" release.sha512 | sha512sum -c --quiet - ); }
check "release.sha512 is still there" test -s "$DIR/release.sha512"
for b in kubeadm kubectl kubelet; do
  if [[ $bad == *" $b "* ]]; then check "tampered $b was deleted" test ! -e "$DIR/$b"
  else check "genuine $b was kept unchanged" intact "$b"; fi
done
finish
