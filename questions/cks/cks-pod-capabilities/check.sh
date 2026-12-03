#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
pod() { k get pods -n "$NS" -l "app=$APP" --field-selector=status.phase=Running -o name | head -1; }
status_field() { local s; s=$(k exec -n "$NS" "$(pod)" -- grep "^$1:" /proc/1/status 2>/dev/null); echo "${s##*[[:space:]]}"; }
only_bind() { [[ $(status_field CapEff) == 0000000000000400 && $(status_field CapBnd) == 0000000000000400 ]]; }
nnp() { [[ $(status_field NoNewPrivs) == 1 ]]; }
serves() { body_is "$APP" "http://$(k get svc "$APP" -n "$NS" -o jsonpath='{.spec.clusterIP}')/"; }
check "Deployment $APP is ready" deploy_ready "$NS" "$APP" 120s
check "the only capability left is NET_BIND_SERVICE" eventually 60 only_bind
check "privilege escalation is disabled (NoNewPrivs)" nnp
check "$APP still answers through its Service" eventually 30 serves
finish
