#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
sudo rm -rf "${DIR:?}"
sudo rmdir /opt/candidates 2>/dev/null || true
