#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lookup() { k run "dns-$RANDOM" -n "$NS" --image="$IMG_BUSYBOX" --restart=Never --rm -i --quiet -- nslookup "$1" 2>/dev/null; }
resolves_to() { grep -qx "$2" <<<"$(lookup "$1" | awk '/^Name:/ {f=1} f && /^Address/ {print $NF}')"; }
svcip=$(k -n "$NS" get svc backend -o jsonpath='{.spec.clusterIP}')
check "CoreDNS Pods Ready" eventually 60 pods_ready kube-system k8s-app=kube-dns 5s
if [[ $MODE == hosts ]]; then
  check "$HOSTNAME_FQ resolves to $HOSTIP" eventually 90 resolves_to "$HOSTNAME_FQ" "$HOSTIP"
else
  check "$ALIAS resolves to Service backend ($svcip)" eventually 90 resolves_to "$ALIAS" "$svcip"
  check "http://$ALIAS:8080 reaches backend" eventually 30 reachable_from "$NS" app=dns-check "http://$ALIAS:8080"
fi
check "kubernetes.default.svc.cluster.local still resolves" resolves_to kubernetes.default.svc.cluster.local "$(k get svc kubernetes -n default -o jsonpath='{.spec.clusterIP}')"
check "backend.$NS.svc.cluster.local still resolves" resolves_to "backend.$NS.svc.cluster.local" "$svcip"
finish
