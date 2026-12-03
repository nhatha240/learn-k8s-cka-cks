#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
pod() { k get pods -n "$NS" -l "app=$APP" --field-selector=status.phase=Running -o name | head -1; }
ro_root() { local o; o=$(k exec -n "$NS" "$(pod)" -- touch /lab-probe 2>&1); grep -qi 'read-only' <<<"$o"; }
writes_dir() { k exec -n "$NS" "$(pod)" -- sh -c "touch $DIR/lab-probe && rm $DIR/lab-probe"; }
runs_as() { [[ $(k exec -n "$NS" "$(pod)" -- id -u) == "$RUNAS" ]]; }
no_new_privs() { [[ $(k exec -n "$NS" "$(pod)" -- grep '^NoNewPrivs:' /proc/1/status) =~ 1$ ]]; }
dir_is_emptydir() { [[ $(k get deploy "$APP" -n "$NS" -o json | jq -r --arg d "$DIR" '.spec.template.spec as $s | $s.containers[0].volumeMounts[]? | select(.mountPath==$d) | .name as $n | $s.volumes[] | select(.name==$n) | has("emptyDir")') == true ]]; }
check "Deployment $APP is fully ready" deploy_ready "$NS" "$APP" 120s
check "root filesystem is read-only" ro_root
check "$DIR is an emptyDir volume" dir_is_emptydir
check "the app can still write to $DIR" writes_dir
check "container runs as UID $RUNAS" runs_as
check "privilege escalation is disabled (NoNewPrivs)" no_new_privs
finish
