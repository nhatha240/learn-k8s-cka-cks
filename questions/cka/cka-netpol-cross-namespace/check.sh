#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
URL="http://db.$NSDB.svc.cluster.local:$PORT"
check "NetworkPolicy $NP exists in $NSDB" exists networkpolicy "$NP" -n "$NSDB"
check "role=api in $NSAPP (team=$TEAM) can connect" reachable_from "$NSAPP" "role=api" "$URL"
check "other Pods in $NSAPP are blocked" unreachable_from "$NSAPP" "role=worker" "$URL"
check "role=api in $NSOTHER is blocked" unreachable_from "$NSOTHER" "role=api" "$URL"
check "Pods in $NSDB itself are blocked" unreachable_from "$NSDB" "role=api" "$URL"
finish
