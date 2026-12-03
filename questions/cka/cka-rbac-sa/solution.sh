#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k -n "$NS" create sa "$SA"
k -n "$NS" create role "$ROLE" --verb="$VERBS_CSV" --resource="$RES"
k -n "$NS" create rolebinding "$RB" --role="$ROLE" --serviceaccount="$NS:$SA"
