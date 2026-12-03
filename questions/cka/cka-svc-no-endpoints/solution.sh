#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k -n "$NS" patch svc "$APP" --type=merge -p '{"spec":{"selector":{"app":"'"$APP"'","tier":"backend"},"ports":[{"port":'"$PORT"',"targetPort":5678}]}}'
