#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
# shellcheck disable=SC2016  # runs on the node
on_node "$NODE" 'if test -f '"$BACKUP"'/modes; then while read -r m o f; do chmod "$m" "$f"; chown "$o" "$f"; done <'"$BACKUP"'/modes; rm -rf '"${BACKUP:?}"'; fi'
eventually 60 node_ready "$NODE" || { echo "node $NODE not Ready after cleanup" >&2; exit 1; }
