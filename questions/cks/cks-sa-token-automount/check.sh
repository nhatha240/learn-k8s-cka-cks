#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
TOKEN=/var/run/secrets/kubernetes.io/serviceaccount/token
no_token_in() { local p; p=$(k get pods -n "$NS" -l "app=$1" --field-selector=status.phase=Running -o name | head -1); [[ -n $p ]] && ! k exec -n "$NS" "$p" -- test -e "$TOKEN"; }
has_token_in() { local p; p=$(k get pods -n "$NS" -l "app=$1" --field-selector=status.phase=Running -o name | head -1); [[ -n $p ]] && k exec -n "$NS" "$p" -- test -s "$TOKEN"; }
only_new_pods() {
  local vols; vols=$(k get pods -n "$NS" -l "app=$APP" -o jsonpath='{range .items[*]}{.metadata.name}:{.spec.volumes[*].name}{"\n"}{end}')
  [[ -n $vols ]] && ! grep -q kube-api-access <<<"$vols"
}
check "Deployment $APP is available" deploy_ready "$NS" "$APP" 90s
check "running pods of $APP have no API token" eventually 90 no_token_in "$APP"
check "no pod of $APP still mounts a token volume" eventually 90 only_new_pods
if [[ $MODE == serviceaccount ]]; then
  check "ServiceAccount $SA has automountServiceAccountToken: false" jp_eq false sa "$SA" -n "$NS" -o jsonpath='{.automountServiceAccountToken}'
  check "ServiceAccount default has automountServiceAccountToken: false" jp_eq false sa default -n "$NS" -o jsonpath='{.automountServiceAccountToken}'
else
  check "ServiceAccount $SA was not changed" jp_eq "" sa "$SA" -n "$NS" -o jsonpath='{.automountServiceAccountToken}'
  check "$OTHER still has its token" has_token_in "$OTHER"
fi
finish
