#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k delete clusterrolebinding -l lab-question="$LAB_QID" --ignore-not-found >/dev/null
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
rm -f "$OUT"
