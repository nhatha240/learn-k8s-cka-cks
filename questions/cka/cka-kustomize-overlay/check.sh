#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
D=(deploy "prod-$APP" -n "$NS")
check "overlay kustomization exists and builds" bash -c "kubectl kustomize $BASEDIR/overlays/prod >/dev/null"
check "overlay references the base" bash -c "grep -qE '\\.\\./\\.\\./base' $BASEDIR/overlays/prod/kustomization.y*ml"
check "Deployment prod-$APP in $NS" exists "${D[@]}"
check "Service prod-$APP in $NS" exists svc "prod-$APP" -n "$NS"
check "replicas=$REPLICAS and Ready" eventually 90 jp_eq "$REPLICAS/$REPLICAS" "${D[@]}" -o jsonpath='{.spec.replicas}/{.status.readyReplicas}'
check "label env=$ENVL on Deployment and Service" bash -c "[[ \$(kubectl --context $LAB_CONTEXT -n $NS get deploy/prod-$APP svc/prod-$APP -o jsonpath='{.items[*].metadata.labels.env}') == '$ENVL $ENVL' ]]"
cm_ok() {
  local cm; cm=$(k get "${D[@]}" -o jsonpath='{.spec.template.spec.containers[0].envFrom[0].configMapRef.name}')
  [[ $cm == prod-app-config-* ]] && [[ "$(k -n "$NS" get cm "$cm" -o jsonpath='{.data.LOG_LEVEL}')" == "$LEVEL" ]]
}
check "Deployment uses generated ConfigMap prod-app-config-<hash> with LOG_LEVEL=$LEVEL" cm_ok
log_ok() { grep -qx "LOG_LEVEL=$LEVEL" <<<"$(k -n "$NS" logs "deploy/prod-$APP" 2>/dev/null)"; }
check "the running Pod sees LOG_LEVEL=$LEVEL" eventually 30 log_ok
finish
