#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
want=$(k get ns "$NS" -o jsonpath='{.metadata.annotations.lab-running-digest}')
spec_img() { k get deploy "$APP" -n "$NS" -o jsonpath='{.spec.template.spec.containers[0].image}'; }
pinned() { [[ $(spec_img) == *@$want ]] && [[ -n $want ]]; }
same_repo() { local r; r=$(spec_img); r=${r%@*}; r=${r%:*}; [[ $r == "${IMG_NGINX%:*}" || $r == "docker.io/library/${IMG_NGINX%:*}" ]]; }
pods_on_digest() { local ids; ids=$(k get pods -n "$NS" -l "app=$APP" -o jsonpath='{range .items[*]}{.status.containerStatuses[0].imageID}{"\n"}{end}'); [[ -n $ids ]] && ! grep -qv "@$want\$" <<<"$ids"; }
check "Deployment image is pinned to the running digest" pinned
check "it is still the same repository" same_repo
check "Deployment $APP is healthy" deploy_ready "$NS" "$APP" 120s
check "all pods run that digest" eventually 60 pods_on_digest
finish
