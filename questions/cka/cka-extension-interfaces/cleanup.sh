#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
sudo rm -rf "/opt/answers/${LAB_QID:?}"
