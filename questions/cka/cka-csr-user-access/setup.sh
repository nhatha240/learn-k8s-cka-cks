#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
k delete csr "$USERN" --ignore-not-found >/dev/null
sudo mkdir -p "$CERTDIR" && sudo chown ubuntu:ubuntu "$CERTDIR"
rm -f "${CERTDIR:?}/${USERN:?}".key "${CERTDIR:?}/${USERN:?}".csr "${CERTDIR:?}/${USERN:?}".crt
openssl genrsa -out "$CERTDIR/$USERN.key" 2048 2>/dev/null
openssl req -new -key "$CERTDIR/$USERN.key" -subj "/CN=$USERN/O=$GROUP" -out "$CERTDIR/$USERN.csr"
