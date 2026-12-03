#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k delete validatingadmissionpolicybinding "$POL" --ignore-not-found >/dev/null
k delete validatingadmissionpolicy "$POL" --ignore-not-found >/dev/null
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
