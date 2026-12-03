#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k create deployment "$APP" -n "$NS" --image="$IMG_NGINX" --replicas=2 --dry-run=client -o yaml | k apply -f - >/dev/null
deploy_ready "$NS" "$APP" 180s
id=$(k get pods -n "$NS" -l "app=$APP" -o jsonpath='{.items[0].status.containerStatuses[0].imageID}')
k annotate ns "$NS" lab-running-digest="${id##*@}" --overwrite >/dev/null
