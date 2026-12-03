#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
running_with() { grep -q -- "$2" <<<"$(pgrep -af "^$1 ")"; }
closed_from_worker() { ! on_node lab-main-w1 "curl -sk -m 4 -o /dev/null https://lab-main-cp:$1/healthz"; }
local_ok() { [[ $(curl -sk -m 4 "https://127.0.0.1:$1/healthz") == ok ]]; }
ready() { [[ $(k get pod -n kube-system "$1-lab-main-cp" -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}') == True ]]; }
check "kube-scheduler runs with --profiling=false" eventually 60 running_with kube-scheduler --profiling=false
check "kube-controller-manager runs with --profiling=false" eventually 60 running_with kube-controller-manager --profiling=false
check "scheduler port 10259 is not reachable from lab-main-w1" closed_from_worker 10259
check "controller-manager port 10257 is not reachable from lab-main-w1" closed_from_worker 10257
check "kube-scheduler is healthy on 127.0.0.1:10259" eventually 60 local_ok 10259
check "kube-controller-manager is healthy on 127.0.0.1:10257" eventually 60 local_ok 10257
both_ready() { ready kube-scheduler && ready kube-controller-manager; }
check "both static pods are Ready" eventually 90 both_ready
finish
