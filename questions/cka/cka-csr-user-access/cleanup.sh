#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k delete csr "$USERN" --ignore-not-found >/dev/null
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
rm -f "${CERTDIR:?}/${USERN:?}".key "${CERTDIR:?}/${USERN:?}".csr "${CERTDIR:?}/${USERN:?}".crt
