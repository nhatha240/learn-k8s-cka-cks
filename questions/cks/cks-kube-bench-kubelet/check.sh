#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
kubelet_code() { curl -sk -o /dev/null -m 5 -w '%{http_code}' "$@" "https://$NODE:10250/pods" 2>/dev/null; }
anon_rejected() { [[ $(kubelet_code) == 401 ]]; }
authz_webhook() { local t; t=$(k create token probe -n "$NS" --duration=10m) && [[ $(kubelet_code -H "Authorization: Bearer $t") == 403 ]]; }
readonly_closed() { [[ $(curl -s -o /dev/null -m 5 -w '%{http_code}' "http://$NODE:10255/healthz" 2>/dev/null) == 000 ]]; }
check "kubelet on $NODE is active" eventually 30 on_node "$NODE" "systemctl is-active --quiet kubelet"
check "anonymous request to :10250 gets 401" eventually 30 anon_rejected
check "a ServiceAccount without RBAC rights gets 403 from :10250 (Webhook authz)" eventually 30 authz_webhook
check "read-only port 10255 is closed" readonly_closed
check "node $NODE is Ready" eventually 90 node_ready "$NODE"
finish
