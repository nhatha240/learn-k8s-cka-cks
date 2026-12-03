#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
check "Service $SVC is headless" jp_eq None svc "$SVC" -n "$NS" -o jsonpath='{.spec.clusterIP}'
check "StatefulSet $STS uses serviceName $SVC" jp_eq "$SVC" statefulset "$STS" -n "$NS" -o jsonpath='{.spec.serviceName}'
check "2 replicas Ready" eventually 150 jp_eq 2 statefulset "$STS" -n "$NS" -o jsonpath='{.status.readyReplicas}'
for i in 0 1; do
  check "PVC data-$STS-$i Bound ($SIZE, local-path)" jp_eq "Bound/local-path/$SIZE" pvc "data-$STS-$i" -n "$NS" \
    -o jsonpath='{.status.phase}/{.spec.storageClassName}/{.spec.resources.requests.storage}'
done
mark="persist-$RANDOM"
persists() {
  k -n "$NS" exec "$STS-0" -- sh -c "echo $mark > $MOUNT/lab-marker.txt" || return 1
  k -n "$NS" delete pod "$STS-0" --wait=true >/dev/null || return 1
  k -n "$NS" wait pod "$STS-0" --for=condition=Ready --timeout=120s >/dev/null 2>&1 || { sleep 5; k -n "$NS" wait pod "$STS-0" --for=condition=Ready --timeout=120s >/dev/null; } || return 1
  [[ "$(k -n "$NS" exec "$STS-0" -- cat "$MOUNT/lab-marker.txt")" == "$mark" ]]
}
check "data in $MOUNT survives deleting Pod $STS-0" persists
dns_ok() { reachable_from "$NS" app=dns-check "http://$STS-1.$SVC.$NS.svc.cluster.local/"; }
check "stable DNS name $STS-1.$SVC.$NS.svc.cluster.local works" eventually 30 dns_ok
finish
