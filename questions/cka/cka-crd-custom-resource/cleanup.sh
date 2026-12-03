#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k delete ns "$NS" --ignore-not-found --wait=true >/dev/null
k delete crd backuppolicies.ops.lab.io --ignore-not-found >/dev/null
sudo rm -rf "/opt/answers/$LAB_QID"
