#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
case $MODE in
  restarts) k get pods -n "$NS" --sort-by='.status.containerStatuses[0].restartCount' -o name | tail -1 | sed 's#pod/##' >"$OUT" ;;
  logline)  for p in $(k get pods -n "$NS" -o name); do grep -qF "$ERR" <<<"$(k logs -n "$NS" "$p")" && echo "${p#pod/}"; done >"$OUT" ;;
  label)    k get pods -n "$NS" -l "team=$TEAM" -o custom-columns=:metadata.name --no-headers | sort >"$OUT" ;;
esac
