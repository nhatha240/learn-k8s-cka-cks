#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
d=$(answer_dir); rm -f "$d/user.txt"
read -r -a us <<<"$USERS"
bad=${us[$BADIDX]}
k create role secret-admin -n "$NS" --verb=get,list,delete --resource=secrets --dry-run=client -o yaml | k apply -f - >/dev/null
for u in "${us[@]}"; do
  k create rolebinding "access-$(printf '%s' "$u$NSW" | sha256sum | cut -c1-6)" -n "$NS" --role=secret-admin --user="$u" --dry-run=client -o yaml | k apply -f - >/dev/null
done
ev() {   # ev <user> <verb> <resource> <name> <code>
  printf '{"kind":"Event","apiVersion":"audit.k8s.io/v1","level":"Metadata","auditID":"%s","stage":"ResponseComplete","requestURI":"/api/v1/namespaces/%s/%s/%s","verb":"%s","user":{"username":"%s","groups":["system:authenticated"]},"sourceIPs":["10.20.%s.%s"],"objectRef":{"resource":"%s","namespace":"%s","name":"%s","apiVersion":"v1"},"responseStatus":{"code":%s},"requestReceivedTimestamp":"2026-12-02T%02d:%02d:11.000000Z"}\n' \
    "$(od -An -tx1 -N8 /dev/urandom | tr -d ' \n')" "$NS" "$3" "$4" "$2" "$1" "$((RANDOM%250))" "$((RANDOM%250))" "$3" "$NS" "$4" "$5" "$((8+RANDOM%10))" "$((RANDOM%60))"
}
sudo mkdir -p "$(dirname "$LOG")"
{
  for i in $(seq 1 40); do u=${us[$((RANDOM%3))]}; ev "$u" get secrets "$SECRET" 200; ev "$u" list secrets "" 200; done
  ev "${us[$(((BADIDX+1)%3))]}" delete secrets "$SECRET-old" 200
  ev "${us[$(((BADIDX+2)%3))]}" delete secrets "$SECRET" 403
  ev "$bad" delete secrets "$SECRET" 200
  for i in $(seq 1 20); do ev "${us[$((RANDOM%3))]}" get configmaps app-config 200; done
} | shuf --random-source=<(yes "$LAB_SEED") | sudo tee "$LOG" >/dev/null
