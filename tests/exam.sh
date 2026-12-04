#!/usr/bin/env bash
# Host-only tests for lib/exam.sh: picker quotas, exclusive groups, determinism, history JSON. No VM needed.
set -euo pipefail
LAB_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
export LAB_ROOT LAB_HOME="$TMP/home" LAB_HISTORY_DIR="$TMP/history" NO_COLOR=1
# shellcheck source=../lib/common.sh
. "$LAB_ROOT/lib/common.sh"
# shellcheck source=../lib/vm.sh
. "$LAB_ROOT/lib/vm.sh"
# shellcheck source=../lib/runner.sh
. "$LAB_ROOT/lib/runner.sh"
# shellcheck source=../lib/session.sh
. "$LAB_ROOT/lib/session.sh"
# shellcheck source=../lib/exam.sh
. "$LAB_ROOT/lib/exam.sh"

fails=0
t() { if "${@:2}"; then printf 'ok   %s\n' "$1"; else printf 'FAIL %s\n' "$1"; fails=$((fails+1)); fi; }

ids_of() { awk '{print $1}' <<<"$1"; }
quota_ok() {   # CKA 17 tasks: largest remainder of 30/25/20/15/10 -> 5/4/3/3/2
  local got; got=$(for id in $(ids_of "$1"); do q_meta "$id" domain; done | sort | uniq -c | awk '{printf "%s=%s ", $2, $1}')
  [[ $got == "cluster-architecture=4 services-networking=3 storage=2 troubleshooting=5 workloads-scheduling=3 " ]] || { echo "  got: $got"; return 1; }
}
no_exclusive_clash() { [[ -z $(for id in $(ids_of "$1"); do q_meta "$id" exclusive; done | grep . | sort | uniq -d) ]]; }
no_duplicates() { [[ -z $(ids_of "$1" | sort | uniq -d) ]]; }
seeds_valid() { awk '$2 < 1 || $2 > 99999 {bad=1} END {exit bad}' <<<"$1"; }

varied=""
for seed in 1 2 3 17 4242 99999; do
  p=$(LAB_HOST_MEM_GB=32 exam_pick cka "$seed")
  t "seed $seed: 17 tasks" [ "$(wc -l <<<"$p" | tr -d ' ')" = 17 ]
  t "seed $seed: domain quotas" quota_ok "$p"
  t "seed $seed: one question per exclusive group" no_exclusive_clash "$p"
  t "seed $seed: no duplicate questions" no_duplicates "$p"
  t "seed $seed: task seeds in range" seeds_valid "$p"
  t "seed $seed: deterministic" [ "$p" = "$(LAB_HOST_MEM_GB=32 exam_pick cka "$seed")" ]
  varied="$varied$(ids_of "$p" | head -1) "
done
t "different seeds give different exams" [ "$(tr ' ' '\n' <<<"$varied" | grep . | sort -u | wc -l | tr -d ' ')" -gt 1 ]
no_upgrade_ctx() { local id; for id in $(ids_of "$1"); do [[ $(q_meta "$id" context) == lab-upgrade ]] && return 1; done; return 0; }
for seed in 1 2 3 7 17 4242; do
  t "16 GB host, seed $seed: no lab-upgrade question" no_upgrade_ctx "$(LAB_HOST_MEM_GB=16 exam_pick cka "$seed")"
  t "16 GB host, seed $seed: domain quotas still met" quota_ok "$(LAB_HOST_MEM_GB=16 exam_pick cka "$seed")"
done
some_upgrade() { local s; for s in $(seq 1 30); do no_upgrade_ctx "$(LAB_HOST_MEM_GB=32 exam_pick cka "$s")" || return 0; done; return 1; }
t "32 GB host: lab-upgrade questions can be picked" some_upgrade
forced() { local s; for s in $(seq 1 30); do no_upgrade_ctx "$(LAB_HOST_MEM_GB=16 LAB_EXAM_UPGRADE=1 exam_pick cka "$s")" || return 0; done; return 1; }
t "16 GB host + LAB_EXAM_UPGRADE=1: lab-upgrade questions can be picked" forced
max_one_disruptive() { [[ $(for id in $(ids_of "$1"); do q_meta "$id" disruptive; done | grep -c true) -le 1 ]]; }
for seed in 1 2 3 7 17 4242 99999; do
  t "seed $seed: at most one disruptive task" max_one_disruptive "$(LAB_HOST_MEM_GB=16 exam_pick cka "$seed")"
done
t "set A is seed 115 (cka)" [ "$(exam_set_seed cka A)" = 115 ]
bad_set() { ! exam_set_seed cka C >/dev/null; }
t "unknown set is an error" bad_set
ab_differ() { [[ $(comm -12 <(ids_of "$(LAB_HOST_MEM_GB=16 exam_pick cka 115)" | sort) <(ids_of "$(LAB_HOST_MEM_GB=16 exam_pick cka 143)" | sort) | wc -l) -le 5 ]]; }
t "cka sets A and B share at most 5 tasks" ab_differ
same_set_everywhere() { [[ "$(LAB_HOST_MEM_GB=16 LAB_EXAM_SET=A exam_pick cka 115)" == "$(LAB_HOST_MEM_GB=64 LAB_EXAM_SET=A exam_pick cka 115)" ]]; }
t "set A is the same exam on a 16 GB and a 64 GB host" same_set_everywhere
unknown_exam_fails() { ! (exam_pick ckad 1) >/dev/null 2>&1; }
t "unknown exam is an error" unknown_exam_fails
cks_quota_ok() {   # CKS 16 tasks: largest remainder of 15/15/10/20/20/20 -> 3/2/2/3/3/3
  local got; got=$(for id in $(ids_of "$(exam_pick cks 7)"); do q_meta "$id" domain; done | sort | uniq -c | awk '{printf "%s=%s ", $2, $1}')
  [[ $got == "cluster-hardening=2 cluster-setup=3 microservice-vulnerabilities=3 monitoring-logging-runtime=3 supply-chain-security=3 system-hardening=2 " ]] || { echo "  got: $got"; return 1; }
}
t "cks: domain quotas" cks_quota_ok
t "cks: one question per exclusive group" no_exclusive_clash "$(exam_pick cks 7)"

# history JSON from a scores file
mkdir -p "$SESSION_DIR"; echo "1 cka-rbac-sa 1" >"$SESSION_DIR/tasks"
session_set mode exam; session_set exam cka; session_set seed 9; session_set started 1000
printf '1 cka-rbac-sa cluster-architecture 4 2 2 4.0\n2 cka-pv-pvc-pod storage 6 0 3 0.0\n' >"$TMP/scores"
history_save "$TMP/scores" >/dev/null
f=$(ls "$LAB_HISTORY_DIR"/*.json)
t "history: percent" [ "$(jq .percent "$f")" = 40 ]
t "history: failed below pass mark" [ "$(jq .passed "$f")" = false ]
t "history: tasks recorded" [ "$(jq '.tasks | length' "$f")" = 2 ]
t "history: seed is a number" [ "$(jq '.seed | type' "$f")" = '"number"' ]
stats_ok() { grep -q "BY DOMAIN" <<<"$(cmd_stats)"; }
t "stats renders" stats_ok

echo
if (( fails == 0 )); then echo "all passed"; else echo "$fails failed"; exit 1; fi
