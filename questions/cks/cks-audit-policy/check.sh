#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
arg() { grep -oE -- "--$1=[^ ]+" <<<"$(pgrep -af '^kube-apiserver ')" | head -1 | cut -d= -f2-; }
api_up() { [[ $(k get --raw /readyz --request-timeout=5s 2>/dev/null) == ok ]]; }
flags_ok() { [[ $(arg audit-policy-file) == "$POLICY" && $(arg audit-log-path) == "$LOG" && $(arg audit-log-maxage) == "$MAXAGE" && $(arg audit-log-maxbackup) == "$MAXBACKUP" ]]; }
P="lab-audit-$LAB_SEED-$(date +%s)"
events() { on_node lab-main-cp "grep -h '$1' $LOG 2>/dev/null"; }    # audit lines that mention a name
probe() {
  k create secret generic "$P-s" -n "$NS" --from-literal=k="topsecret-$LAB_SEED" >/dev/null 2>&1
  case $RES in
    configmaps)      k create configmap "$P-r" -n "$NS" --from-literal=k=v >/dev/null 2>&1; k create configmap "$P-o" -n default --from-literal=k=v >/dev/null 2>&1 ;;
    deployments)     k create deployment "$P-r" -n "$NS" --image="$IMG_BUSYBOX" --replicas=0 >/dev/null 2>&1; k create deployment "$P-o" -n default --image="$IMG_BUSYBOX" --replicas=0 >/dev/null 2>&1 ;;
    serviceaccounts) k create serviceaccount "$P-r" -n "$NS" >/dev/null 2>&1; k create serviceaccount "$P-o" -n default >/dev/null 2>&1 ;;
  esac
  sleep 5
}
secret_metadata() { local e; e=$(events "$P-s"); grep -q '"level":"Metadata"' <<<"$e" && ! grep -q "topsecret" <<<"$e"; }
res_requestresponse() { local e; e=$(events "$P-r"); grep -q '"level":"RequestResponse"' <<<"$e" && grep -q '"requestObject"' <<<"$e"; }
others_none() { [[ -z $(events "$P-o") ]]; }
no_received() { ! grep -q '"stage":"RequestReceived"' <<<"$(events "$P-")"; }
check "API server is healthy" eventually 240 api_up
check "audit flags: policy, path, maxage $MAXAGE, maxbackup $MAXBACKUP" eventually 60 flags_ok
probe
check "secret creation logged at Metadata, without data" eventually 20 secret_metadata
check "$RES in $NS logged at RequestResponse" eventually 20 res_requestresponse
check "$RES in another namespace not logged" others_none
check "stage RequestReceived is omitted" no_received
k delete secret "$P-s" -n "$NS" >/dev/null 2>&1; k delete "$RES" "$P-r" -n "$NS" >/dev/null 2>&1; k delete "$RES" "$P-o" -n default >/dev/null 2>&1
finish
