#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
d=$(answer_dir); rm -f "$d/admins.txt"
read -r b1 b2 <<<"$BADSA"
bad="$b1"; [[ $MODE == two ]] && bad="$b1 $b2"
mk() {   # mk <sa> <clusterrole> <binding-name>
  k create serviceaccount "$1" -n "$NS" --dry-run=client -o yaml | k apply -f - >/dev/null
  k create clusterrolebinding "$3" --clusterrole="$2" --serviceaccount="$NS:$1" --dry-run=client -o yaml | k apply -f - >/dev/null
  k label clusterrolebinding "$3" lab-question="$LAB_QID" --overwrite >/dev/null
}
for sa in $bad; do mk "$sa" cluster-admin "$NSW-$sa-access"; done
mk "$OKSA" view "$NSW-$OKSA-access"
[[ $MODE == one ]] && mk "$b2" edit "$NSW-$b2-access"
true
