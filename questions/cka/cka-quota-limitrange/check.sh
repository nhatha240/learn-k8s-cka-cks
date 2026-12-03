#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
Q=(resourcequota tenant-quota -n "$NS")
L=(limitrange tenant-limits -n "$NS")
check "quota: pods=$PODS" jp_eq "$PODS" "${Q[@]}" -o jsonpath='{.spec.hard.pods}'
check "quota: requests.cpu=$REQCPU, requests.memory=$REQMEM" jp_eq "$REQCPU/$REQMEM" "${Q[@]}" \
  -o jsonpath='{.spec.hard.requests\.cpu}/{.spec.hard.requests\.memory}'
check "limitrange: default request $DEFCPU/$DEFMEM" jp_eq "$DEFCPU/$DEFMEM" "${L[@]}" \
  -o jsonpath='{.spec.limits[?(@.type=="Container")].defaultRequest.cpu}/{.spec.limits[?(@.type=="Container")].defaultRequest.memory}'
check "limitrange: default limit 500m/$MAXMEM, max memory $MAXMEM" jp_eq "500m/$MAXMEM/$MAXMEM" "${L[@]}" \
  -o jsonpath='{.spec.limits[?(@.type=="Container")].default.cpu}/{.spec.limits[?(@.type=="Container")].default.memory}/{.spec.limits[?(@.type=="Container")].max.memory}'
check "Pod quota-test is Running" eventually 60 pod_running "$NS" quota-test
check "quota-test got the defaults injected" jp_eq "$DEFCPU/$DEFMEM/$MAXMEM" pod quota-test -n "$NS" \
  -o jsonpath='{.spec.containers[0].resources.requests.cpu}/{.spec.containers[0].resources.requests.memory}/{.spec.containers[0].resources.limits.memory}'
too_big_rejected() {
  ! k run "too-big-$RANDOM" -n "$NS" --image="$IMG_NGINX" --restart=Never --dry-run=server \
      --overrides='{"spec":{"containers":[{"name":"c","image":"'"$IMG_NGINX"'","resources":{"limits":{"memory":"8Gi"}}}]}}' >/dev/null 2>&1
}
check "a container asking for 8Gi memory is rejected" too_big_rejected
finish
