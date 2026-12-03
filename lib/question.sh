# shellcheck shell=bash
# First line of every question script:   . /opt/lab/lib/question.sh
# Loads safety guards, grading helpers and this question's params for the current seed.
set -uo pipefail
LAB_LIB="${LAB_LIB:-/opt/lab/lib}"
LAB_QDIR="${LAB_QDIR:-$(cd "$(dirname "${BASH_SOURCE[1]}")" && pwd)}"
LAB_QID="${LAB_QID:-$(basename "$LAB_QDIR")}"
if [[ -z ${LAB_CONTEXT:-} ]]; then
  LAB_CONTEXT=$(awk '/^context:/ {print $2}' "$LAB_QDIR/meta.yaml")
fi
export LAB_QDIR LAB_QID LAB_CONTEXT
# shellcheck source=../versions.env
set -a; . "$LAB_LIB/../versions.env"; set +a
# shellcheck source=safety.sh
. "$LAB_LIB/safety.sh"
# shellcheck source=assert.sh
. "$LAB_LIB/assert.sh"
# shellcheck source=params.sh
. "$LAB_LIB/params.sh"
# shellcheck source=/dev/null
[[ -f $LAB_QDIR/params.sh ]] && . "$LAB_QDIR/params.sh"
