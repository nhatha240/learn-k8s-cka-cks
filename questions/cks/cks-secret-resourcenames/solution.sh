#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k -n "$NS" create role "$ROLE" --verb=get --resource=secrets --resource-name="$SECRET"
k -n "$NS" create rolebinding "$ROLE" --role="$ROLE" --serviceaccount="$NS:$SA"
