# shellcheck shell=bash
# Deterministic per-seed variants (anti-memorization).
# A question's params.sh calls:
#   param NS     pick  team-a team-b ops-x      # choose one
#   param PORT   int   30000 30999              # integer in [lo, hi]
#   param APP    word                           # word from the pool below
#   param SUF    hex   4                        # n hex chars
#   param PATHS  sample 2 /api /shop /admin     # n distinct items, space separated
# The same (seed, question id, param name) always gives the same value, regardless of order.

LAB_SEED="${LAB_SEED:-0}"
LAB_QID="${LAB_QID:-unknown}"
LAB_PARAM_NAMES=""

_LAB_WORDS=(atlas birch cobalt delta ember falcon garnet harbor iris jade kestrel lumen maple nova onyx pebble quartz
  raven saffron tundra umber vortex willow xenon yarrow zephyr amber basil cedar dune fjord glacier hazel indigo juniper)

_lab_hash() {   # _lab_hash <key> [salt] -> non-negative int
  local h; h=$(printf '%s' "$LAB_SEED:$LAB_QID:$1:${2:-}" | sha256sum | cut -c1-8)
  echo $(( 16#$h ))
}

param() {
  local name=$1 kind=$2; shift 2
  [[ $name =~ ^[A-Z][A-Z0-9_]*$ ]] || { echo "param: bad name '$name'" >&2; return 1; }
  case $name in
    PATH|HOME|USER|SHELL|PWD|TERM|LANG|KUBECONFIG|HOSTNAME|UID|EUID|PPID|GROUPS|RANDOM|SECONDS|IFS) echo "param: '$name' is a reserved env name" >&2; return 1 ;;
  esac
  [[ $name == LAB_* ]] && { echo "param: LAB_* names are reserved" >&2; return 1; }
  # an explicit env override wins (lets selftest/debug pin a value)
  if [[ -n ${!name:-} ]]; then LAB_PARAM_NAMES="$LAB_PARAM_NAMES $name"; export "${name?}"; return; fi
  local v h
  case "$kind" in
    pick)   local a=("$@"); h=$(_lab_hash "$name"); v=${a[$(( h % ${#a[@]} ))]} ;;
    int)    h=$(_lab_hash "$name"); v=$(( $1 + h % ($2 - $1 + 1) )) ;;
    word)   h=$(_lab_hash "$name"); v=${_LAB_WORDS[$(( h % ${#_LAB_WORDS[@]} ))]} ;;
    hex)    v=$(printf '%s' "$LAB_SEED:$LAB_QID:$name" | sha256sum | cut -c1-"$1") ;;
    sample) local n=$1; shift; local pool=("$@") out=() i=0 j
            while (( ${#out[@]} < n && ${#pool[@]} > 0 )); do
              h=$(_lab_hash "$name" "$i"); j=$(( h % ${#pool[@]} ))
              out+=("${pool[$j]}"); pool=("${pool[@]:0:$j}" "${pool[@]:$((j+1))}"); i=$((i+1))
            done; v="${out[*]}" ;;
    *) echo "param: unknown kind '$kind'" >&2; return 1 ;;
  esac
  printf -v "$name" '%s' "$v"; export "${name?}"
  LAB_PARAM_NAMES="$LAB_PARAM_NAMES $name"
}

# derive NAME value: a param computed from other params (also rendered into task.md)
derive() {
  [[ -n ${!1:-} && " $LAB_PARAM_NAMES " != *" $1 "* ]] || printf -v "$1" '%s' "$2"
  export "${1?}"; LAB_PARAM_NAMES="$LAB_PARAM_NAMES $1"
}

# Print NAME=value for every param (used by the host to render task.md).
params_dump() { local n; for n in $LAB_PARAM_NAMES; do printf '%s=%s\n' "$n" "${!n}"; done; }
