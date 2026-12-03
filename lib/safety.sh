# shellcheck shell=bash
# Sourced FIRST by every question script (runs inside lab-main-cp as user ubuntu).
# Guards: we are inside a lab VM, KUBECONFIG is the lab file, the target context is lab-* and points at a lab node.

_lab_abort() { echo "SAFETY ABORT: $*" >&2; exit 99; }

[[ $(hostname) == lab-*-cp ]] || _lab_abort "question scripts only run inside a lab control-plane VM (got $(hostname))"
export KUBECONFIG=/home/ubuntu/.kube/config
[[ -f $KUBECONFIG ]] || _lab_abort "lab kubeconfig missing: $KUBECONFIG"

LAB_CONTEXT="${LAB_CONTEXT:-lab-main}"
[[ $LAB_CONTEXT == lab-* ]] || _lab_abort "context '$LAB_CONTEXT' does not start with lab-"
# not "kubectl ... | grep -q": with pipefail, grep exiting early SIGPIPEs kubectl and the check fails at random
grep -qx "$LAB_CONTEXT" <<<"$(kubectl config get-contexts -o name 2>/dev/null)" || _lab_abort "context '$LAB_CONTEXT' not in $KUBECONFIG"

# the context's API server must be one of the lab VMs listed in /etc/hosts
_lab_server=$(kubectl config view -o jsonpath="{.clusters[?(@.name==\"$LAB_CONTEXT\")].cluster.server}")
_lab_host=${_lab_server#https://}; _lab_host=${_lab_host%%:*}
grep -E "^$_lab_host lab-" /etc/hosts >/dev/null || _lab_abort "API server $_lab_server is not a lab VM"
unset _lab_server _lab_host
export LAB_CONTEXT

# All kubectl calls in question scripts go through k (explicit context, never current-context).
k() { kubectl --context "$LAB_CONTEXT" "$@"; }
# Helm with the same explicit context.
h() { helm --kube-context "$LAB_CONTEXT" "$@"; }

# Run a command as root on a lab node. On this VM itself use sudo directly.
on_node() {
  local node=$1; shift
  [[ $node == lab-* ]] || _lab_abort "on_node: '$node' is not a lab node"
  if [[ $node == "$(hostname)" ]]; then sudo bash -c "$*"
  else ssh -o BatchMode=yes -o ConnectTimeout=10 "$node" sudo bash -c "$(printf '%q' "$*")"; fi
}

# Nodes of the target cluster, from /etc/hosts.
cluster_nodes_of() {   # lab-main -> lab-main-*, lab-upgrade -> lab-upg-*
  case "$1" in lab-main) awk '$2 ~ /^lab-main-/ {print $2}' /etc/hosts;; lab-upgrade) awk '$2 ~ /^lab-upg-/ {print $2}' /etc/hosts;; esac
}

# Create (idempotently) a namespace owned by the current question, so selftest can verify cleanup.
lab_ns() {
  local ns
  for ns in "$@"; do
    k create ns "$ns" --dry-run=client -o yaml | k apply -f - >/dev/null
    k label ns "$ns" lab-question="$LAB_QID" --overwrite >/dev/null
  done
}

# Answer directory for "write the result to a file" tasks (on lab-main-cp, the exam terminal).
answer_dir() { local d="/opt/answers/$LAB_QID"; sudo mkdir -p "$d" && sudo chown ubuntu:ubuntu "$d" && echo "$d"; }
