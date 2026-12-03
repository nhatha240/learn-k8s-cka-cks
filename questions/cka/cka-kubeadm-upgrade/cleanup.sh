#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
# An upgrade cannot be undone: the runner restores the lab-upgrade snapshot (meta.yaml: restore).
true
