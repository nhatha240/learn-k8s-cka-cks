#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k taint node "$NODE" "$TKEY=$TVAL:$EFFECT" --overwrite >/dev/null
k label node "$NODE" "$LKEY=$LVAL" --overwrite >/dev/null
