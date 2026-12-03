#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node "$NODE" "mkdir -p $BACKUP && { test -f $BACKUP/modes || stat -c '%a %U:%G %n' $FILES >$BACKUP/modes; }"
for f in $BAD; do on_node "$NODE" "chmod 0666 $f && chown ubuntu:ubuntu $f"; done
true
