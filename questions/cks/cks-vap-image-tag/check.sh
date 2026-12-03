#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
D=sha256:0000000000000000000000000000000000000000000000000000000000000000
try() { k create deployment "tag-probe-$LAB_SEED" -n "$1" --image="$2" --dry-run=server 2>&1; }
admitted() { local o; o=$(try "$@"); ! grep -qi 'denied' <<<"$o"; }
denied_with_msg() { local o; o=$(try "$@"); grep -qF "$MSG" <<<"$o"; }
check "binding $POL denies" jp_match Deny validatingadmissionpolicybinding "$POL" -o jsonpath='{.spec.validationActions}'
if [[ $MODE == tag ]]; then
  check "nginx:latest is rejected with the message" eventually 30 denied_with_msg "$NS" nginx:latest
  check "ghcr.io/acme/api (no tag) is rejected" denied_with_msg "$NS" ghcr.io/acme/api
  check "registry:5000/team/app (port, no tag) is rejected" denied_with_msg "$NS" registry.lab:5000/team/app
  check "nginx:1.31.10 is admitted" admitted "$NS" nginx:1.31.10
  check "nginx@sha256:... is admitted" admitted "$NS" "nginx@$D"
else
  check "nginx:1.31.10 is rejected with the message" eventually 30 denied_with_msg "$NS" nginx:1.31.10
  check "nginx:latest is rejected" denied_with_msg "$NS" nginx:latest
  check "nginx@sha256:... is admitted" admitted "$NS" "nginx@$D"
  check "ghcr.io/acme/api:1.2@sha256:... is admitted" admitted "$NS" "ghcr.io/acme/api:1.2@$D"
fi
check "other namespaces are not affected" admitted default nginx:latest
finish
