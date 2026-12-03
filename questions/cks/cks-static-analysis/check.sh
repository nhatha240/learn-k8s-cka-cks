#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
DF="$DIR/Dockerfile"
froms() { grep -iE '^[[:space:]]*FROM[[:space:]]' "$DF" | awk '{print $2}'; }
base_ok() { [[ $(froms | tail -1) == "$BASE" ]]; }
no_latest() { local f; for f in $(froms); do [[ $f == *:latest || ${f##*/} != *:* ]] && [[ $f != *@sha256:* ]] && return 1; done; return 0; }
no_secret() { ! grep -q "$SECRETENV" "$DF"; }
user_ok() { [[ $(grep -iE '^[[:space:]]*USER[[:space:]]' "$DF" | tail -1 | awk '{print $2}') == "$RUNAS" ]]; }
dry_clean() { local o; o=$(k apply --dry-run=server -f "$DIR/deploy.yaml" 2>&1) && ! grep -qiE 'warning|forbidden|violate' <<<"$o"; }
same_workload() { [[ $(k get deploy "$APP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].image} {.spec.template.spec.containers[0].command}') == "$IMG_BUSYBOX [\"sleep\",\"infinity\"]" ]]; }
runs_as() { local p; p=$(k get pods -n "$NS" -l "app=$APP" --field-selector=status.phase=Running -o name | head -1); [[ -n $p && $(k exec -n "$NS" "$p" -- id -u) == "$RUNAS" ]]; }
check "Dockerfile base image is $BASE" base_ok
check "no FROM uses latest or an untagged image" no_latest
check "no $SECRETENV in the Dockerfile" no_secret
check "last USER is $RUNAS" user_ok
check "deploy.yaml passes the restricted standard (server dry-run, no warnings)" dry_clean
check "Deployment $APP keeps its image and command" same_workload
check "Deployment $APP is ready" deploy_ready "$NS" "$APP" 120s
check "container runs as UID $RUNAS" runs_as
finish
