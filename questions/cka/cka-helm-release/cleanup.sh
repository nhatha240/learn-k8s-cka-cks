#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
h uninstall "$REL" -n "$NS" >/dev/null 2>&1 || true
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
sudo rm -rf "${CHARTDIR:?}"
