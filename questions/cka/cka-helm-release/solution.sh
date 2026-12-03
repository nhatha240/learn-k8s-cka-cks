#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
case $MODE in
  install)  h install "$REL" "$CHARTDIR/webapp-1.0.0.tgz" -n "$NS" --set replicaCount="$REPLICAS" --set service.type=NodePort --wait --timeout 3m ;;
  upgrade)  h upgrade "$REL" "$CHARTDIR/webapp-2.0.0.tgz" -n "$NS" --reuse-values --set replicaCount="$REPLICAS" --wait --timeout 3m ;;
  rollback) h rollback "$REL" 1 -n "$NS" --wait --timeout 3m ;;
esac
