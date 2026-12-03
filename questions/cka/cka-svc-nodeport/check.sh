#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
S=(svc "$SVC" -n "$NS")
check "Service $SVC is type NodePort" jp_eq NodePort "${S[@]}" -o jsonpath='{.spec.type}'
check "port $PORT -> targetPort web, nodePort $NODEPORT" jp_eq "$PORT/web/$NODEPORT" "${S[@]}" -o jsonpath='{.spec.ports[0].port}/{.spec.ports[0].targetPort}/{.spec.ports[0].nodePort}'
for n in lab-main-w1 lab-main-w2; do
  ip=$(awk -v n="$n" '$2==n {print $1}' /etc/hosts)
  check "answers on $n ($ip:$NODEPORT)" eventually 30 body_is "$APP-ok" "http://$ip:$NODEPORT"
done
finish
