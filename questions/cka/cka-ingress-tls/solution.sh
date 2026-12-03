#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k -n "$NS" create secret tls "$SECRET" --cert="$CERTDIR/$HOSTW.crt" --key="$CERTDIR/$HOSTW.key"
k -n "$NS" create ingress "$APP" --class=cilium --rule="$HOST/*=$APP:80,tls=$SECRET"
