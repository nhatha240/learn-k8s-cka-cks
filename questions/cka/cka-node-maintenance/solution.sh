#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k drain "$NODE" --ignore-daemonsets --delete-emptydir-data --force --timeout=180s
k uncordon "$NODE"
