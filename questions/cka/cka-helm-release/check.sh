#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
status_json() { h status "$REL" -n "$NS" -o json 2>/dev/null; }
chart_is() { [[ "$(status_json | jq -r '.chart.metadata.version // empty' 2>/dev/null)" == "$1" ]] ||
             [[ "$(h list -n "$NS" -o json | jq -r --arg r "$REL" '.[]|select(.name==$r).chart')" == "webapp-$1" ]]; }
deployed() { [[ "$(h list -n "$NS" -o json | jq -r --arg r "$REL" '.[]|select(.name==$r).status')" == deployed ]]; }
values_have() { h get values "$REL" -n "$NS" -o json | jq -e "$1" >/dev/null; }
DEP="$REL-webapp"
check "release $REL is deployed" deployed
case $MODE in
  install)
    check "chart version 1.0.0" chart_is 1.0.0
    check "replicaCount=$REPLICAS" values_have ".replicaCount == $REPLICAS"
    check "service.type=NodePort" jp_eq NodePort svc "$DEP" -n "$NS" -o jsonpath='{.spec.type}';;
  upgrade)
    check "chart version 2.0.0" chart_is 2.0.0
    check "replicaCount=$REPLICAS" values_have ".replicaCount == $REPLICAS"
    check "service.type is still NodePort" jp_eq NodePort svc "$DEP" -n "$NS" -o jsonpath='{.spec.type}'
    check "release has 2 revisions (upgraded, not reinstalled)" bash -c "[[ \$(helm --kube-context $LAB_CONTEXT history $REL -n $NS -o json | jq length) -ge 2 ]]" ;;
  rollback)
    check "running chart is 1.0.0 again" chart_is 1.0.0
    check "image tag is no longer the broken one" values_have '(.image.tag // "") != "9.99-does-not-exist"'
    check "history shows a rollback (revision >= 3)" bash -c "[[ \$(helm --kube-context $LAB_CONTEXT history $REL -n $NS -o json | jq length) -ge 3 ]]" ;;
esac
want=$([[ $MODE == rollback ]] && echo 1 || echo "$REPLICAS")
check "Deployment $DEP has $want Ready replica(s)" eventually 90 jp_eq "$want" deploy "$DEP" -n "$NS" -o jsonpath='{.status.readyReplicas}'
finish
