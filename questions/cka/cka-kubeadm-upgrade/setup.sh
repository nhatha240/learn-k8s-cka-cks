#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
# The cluster comes from the clean snapshot at v$FROM. Only verify the starting point.
grep -q "v$FROM" <<<"$(k get nodes -o jsonpath='{.items[*].status.nodeInfo.kubeletVersion}')"
