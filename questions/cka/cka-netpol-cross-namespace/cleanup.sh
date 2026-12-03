#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k delete ns "$NSDB" "$NSAPP" "$NSOTHER" --ignore-not-found --wait=true >/dev/null
