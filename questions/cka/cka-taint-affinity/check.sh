#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
P=(pod "$POD" -n "$NS")
check "Pod $POD is Running" eventually 60 pod_running "$NS" "$POD"
check "Pod $POD runs on $NODE" jp_eq "$NODE" "${P[@]}" -o jsonpath='{.spec.nodeName}'
tolerates() {
  k get "${P[@]}" -o json | jq -e --arg k "$TKEY" --arg v "$TVAL" --arg e "$EFFECT" \
    '.spec.tolerations[]? | select((.key==$k) and ((.operator=="Exists") or (.value==$v)) and ((.effect==$e) or (.effect==null) or (.effect=="")))' >/dev/null
}
check "Pod tolerates $TKEY=$TVAL:$EFFECT" tolerates
affinity() {
  k get "${P[@]}" -o json | jq -e --arg k "$LKEY" --arg v "$LVAL" \
    '.spec.affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms[].matchExpressions[]?
     | select(.key==$k and .operator=="In" and (.values|index($v)))' >/dev/null
}
check "Pod uses required nodeAffinity $LKEY In [$LVAL]" affinity
check "no nodeSelector used" jp_eq "" "${P[@]}" -o jsonpath='{.spec.nodeSelector}'
check "taint still on $NODE" jp_match "$TKEY" node "$NODE" -o jsonpath='{.spec.taints[*].key}'
finish
