#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
k delete priorityclass "$PC" --ignore-not-found >/dev/null
k delete priorityclass -l "lab-question=$LAB_QID" --ignore-not-found >/dev/null
