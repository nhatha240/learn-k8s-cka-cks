#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
check "snapshot file $SNAP exists" on_node lab-main-cp "test -s $SNAP"
check "it is a valid etcd snapshot" on_node lab-main-cp "etcdutl snapshot status $SNAP -w json >/dev/null"
check "it contains ConfigMap backup-marker ($MARK)" on_node lab-main-cp "grep -qa -- '$MARK' $SNAP"
check "etcd is still running" pods_ready kube-system component=etcd 10s
finish
