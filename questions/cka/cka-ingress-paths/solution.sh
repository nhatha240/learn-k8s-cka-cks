#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k -n "$NS" create ingress "$ING" --class=cilium \
  --rule="$HOST$P1*=$S1:$PORT1" --rule="$HOST$P2*=$S2:$PORT2"
