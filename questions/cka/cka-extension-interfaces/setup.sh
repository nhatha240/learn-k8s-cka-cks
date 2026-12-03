#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
answer_dir >/dev/null; rm -f "${OUT:?}"
