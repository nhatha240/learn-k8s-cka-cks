#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k delete validatingadmissionpolicybinding "$POL" --ignore-not-found >/dev/null
k delete validatingadmissionpolicy "$POL" --ignore-not-found >/dev/null
