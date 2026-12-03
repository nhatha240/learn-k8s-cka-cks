#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k delete ns "$NS" "$NS2" --ignore-not-found --wait=true >/dev/null
k delete pod -n default -l lab-probe=true --ignore-not-found >/dev/null
