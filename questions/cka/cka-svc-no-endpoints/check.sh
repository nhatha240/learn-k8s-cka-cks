#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
app_answers() {
  [[ "$(k run "probe-$RANDOM" -n "$NS" --image="$IMG_CURL" --restart=Never --rm -i --quiet \
        --command -- curl -s -m 5 "http://$APP.$NS:$PORT" 2>/dev/null)" == hello-from-"$APP"* ]]
}
check "Service $APP has ready endpoints" eventually 30 jp_match '[0-9]' endpointslices -n "$NS" \
  -l "kubernetes.io/service-name=$APP" -o jsonpath='{.items[*].endpoints[?(@.conditions.ready==true)].addresses[*]}'
check "http://$APP.$NS:$PORT returns the app response" eventually 30 app_answers
check "Service port is still $PORT" jp_eq "$PORT" svc "$APP" -n "$NS" -o jsonpath='{.spec.ports[0].port}'
check "Deployment unchanged (tier=backend, port name http)" jp_eq "backend/http" deploy "$APP" -n "$NS" \
  -o jsonpath='{.spec.template.metadata.labels.tier}/{.spec.template.spec.containers[0].ports[0].name}'
finish
