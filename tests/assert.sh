#!/usr/bin/env bash
# Host-only tests for lib/assert.sh scoring (check/finish with LAB_BASELINE). No VM needed.
set -uo pipefail
LAB_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
fails=0
t() { if "${@:2}"; then printf 'ok   %s\n' "$1"; else printf 'FAIL %s\n' "$1"; fails=$((fails+1)); fi; }

# score <baseline> <check results "desc=0|1" ...>: prints the SCORE line of a fake check.sh
score() {
  local base=$1; shift
  ( export LAB_BASELINE=$base
    # shellcheck source=../lib/assert.sh
    . "$LAB_ROOT/lib/assert.sh"
    local c
    for c in "$@"; do check "${c%=*}" test "${c#*=}" = 1; done
    finish ) | sed -n 's/^SCORE //p'
}
is() { [[ $1 == "$2" ]] || { echo "  got $1, want $2"; return 1; }; }

t "no baseline: plain ratio"                         is "$(score "" main=1 guard=1 other=0)" 2/3
t "untouched task: baseline checks give nothing"    is "$(score $'guard' main=0 other=0 guard=1)" 0/3
t "solved task: baseline checks count"               is "$(score $'guard' main=1 other=1 guard=1)" 3/3
t "solved but broke a guard: loses that point"       is "$(score $'guard' main=1 other=1 guard=0)" 2/3
t "half solved: guard still withheld"                is "$(score $'guard' main=1 other=0 guard=1)" 1/3
t "everything held at baseline: plain ratio"         is "$(score $'a\nb' a=0 b=1)" 1/2
t "multi-line baseline matches exact lines only"     is "$(score $'image unchanged\nport still 80' 'fix=0' 'image unchanged=1' 'port still 80=1')" 0/3
exit_all_pass() { ( export LAB_BASELINE=guard; . "$LAB_ROOT/lib/assert.sh"; check main true; check guard true; finish ) >/dev/null; }
t "finish exits 0 only when everything passes"       exit_all_pass
echo; if (( fails == 0 )); then echo "all passed"; else echo "$fails failed"; exit 1; fi
