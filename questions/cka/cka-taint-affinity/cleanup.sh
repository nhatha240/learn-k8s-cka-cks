#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
k taint node "$NODE" "$TKEY=$TVAL:$EFFECT-" >/dev/null 2>&1 || true
k label node "$NODE" "$LKEY-" >/dev/null 2>&1 || true
