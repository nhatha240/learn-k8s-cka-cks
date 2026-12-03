#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
try() {   # try <ns> <image> [init-image]: server-side dry-run of a pod; 0 = admitted
  local ov='{"spec":{"containers":[{"name":"c","image":"'"$2"'"}]'
  [[ -n ${3:-} ]] && ov="$ov"',"initContainers":[{"name":"i","image":"'"$3"'"}]'
  k run "vap-probe-$LAB_SEED" -n "$1" --image="$2" --restart=Never --dry-run=server --overrides="$ov}}" >/dev/null 2>&1
}
good="${ALLOWED}lab/app:1.0"
both_exist() { exists validatingadmissionpolicy "$POL" && exists validatingadmissionpolicybinding "$POL"; }
check "policy and binding $POL exist" both_exist
check "binding uses validationActions Deny" jp_match Deny validatingadmissionpolicybinding "$POL" -o jsonpath='{.spec.validationActions}'
check "namespace $NS has label $LABEL" jp_eq enforced ns "$NS" -o jsonpath='{.metadata.labels.image-policy}'
check "pod with an allowed image is admitted in $NS" eventually 20 try "$NS" "$good"
check "pod with docker.io image is rejected in $NS" eventually 30 not try "$NS" docker.io/library/nginx:1.27
check "pod with a bad initContainer image is rejected in $NS" not try "$NS" "$good" quay.io/evil/init:1
check "pods in namespace default are not affected" try default docker.io/library/nginx:1.27
finish
