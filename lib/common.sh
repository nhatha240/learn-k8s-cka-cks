# shellcheck shell=bash
# Host-side helpers. Sourced by bin/lab. Never touches ~/.kube/config.

LAB_ROOT="${LAB_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
LAB_HOME="${LAB_HOME:-$HOME/.k8s-exam-lab}"
export LAB_ROOT LAB_HOME
export KUBECONFIG="$LAB_HOME/kubeconfig"   # explicit, always; never the default kubeconfig

# shellcheck source=../versions.env
. "$LAB_ROOT/versions.env"

if [[ -t 1 && -z ${NO_COLOR:-} ]]; then C_B=$'\e[1m' C_G=$'\e[32m' C_Y=$'\e[33m' C_R=$'\e[31m' C_0=$'\e[0m'; else C_B='' C_G='' C_Y='' C_R='' C_0=''; fi
log()  { printf '%s==>%s %s\n' "$C_B" "$C_0" "$*"; }
ok()   { printf '%s✓%s %s\n' "$C_G" "$C_0" "$*"; }
warn() { printf '%s!%s %s\n' "$C_Y" "$C_0" "$*" >&2; }
die()  { printf '%s✗%s %s\n' "$C_R" "$C_0" "$*" >&2; exit 1; }

host_os()   { uname -s; }
host_arch() { case "$(uname -m)" in x86_64|amd64) echo amd64;; arm64|aarch64) echo arm64;; *) uname -m;; esac; }
host_mem_gb() {
  [[ -n ${LAB_HOST_MEM_GB:-} ]] && { echo "$LAB_HOST_MEM_GB"; return; }   # tests can pretend another size
  if [[ "$(host_os)" == Darwin ]]; then echo $(( $(sysctl -n hw.memsize) / 1073741824 ))
  else awk '/MemTotal/ {printf "%d", $2/1048576}' /proc/meminfo; fi
}

need() { command -v "$1" >/dev/null 2>&1; }
