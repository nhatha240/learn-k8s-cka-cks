#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
cf=$(k -n kube-system get cm coredns -o jsonpath='{.data.Corefile}')
if [[ $MODE == hosts ]]; then
  ins="    hosts {\n       $HOSTIP $HOSTNAME_FQ\n       fallthrough\n    }"
else
  ins="    rewrite name exact $ALIAS backend.$NS.svc.cluster.local"
fi
cf=$(printf '%s\n' "$cf" | awk -v ins="$ins" '{print} /^\.:53 \{/ && !done {gsub(/\\n/, "\n", ins); print ins; done=1}')
k -n kube-system create cm coredns --from-literal=Corefile="$cf" --dry-run=client -o yaml | k apply -f - 2>/dev/null
k -n kube-system rollout restart deploy coredns
k -n kube-system rollout status deploy coredns --timeout=120s
