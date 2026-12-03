#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node "$NODE" "chmod 600 $FILES && chown root:root $FILES"
