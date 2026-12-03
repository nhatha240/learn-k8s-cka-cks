# shellcheck shell=bash
# Host-side question runner. Scripts run inside lab-main-cp (it has the lab kubeconfig + ssh to every node).

RUNNER_VM=lab-main-cp
export SESSION_DIR="$LAB_HOME/session"

q_dir() {   # q_dir <id> -> questions/<exam>/<id> (relative to LAB_ROOT)
  local d
  for d in "$LAB_ROOT"/questions/*/"$1"; do [[ -d $d ]] && { echo "${d#"$LAB_ROOT"/}"; return; }; done
  die "unknown question id: $1"
}
q_all() {   # q_all [exam] -> ids
  local d exam=${1:-}
  for d in "$LAB_ROOT"/questions/*/*/; do
    [[ -f $d/meta.yaml ]] || continue
    [[ -z $exam || $d == "$LAB_ROOT/questions/$exam/"* ]] && basename "$d"
  done
}
q_meta() { awk -v k="$2:" '$1==k {sub(/^[^:]*:[ ]*/, ""); print; exit}' "$LAB_ROOT/$(q_dir "$1")/meta.yaml"; }

bundle_push() {
  [[ $(vm_state "$RUNNER_VM") == Running ]] || die "$RUNNER_VM is not running - run 'lab up'"
  vm_push_bundle "$RUNNER_VM" >/dev/null
}

# q_exec <id> <phase> <seed> [logfile]: run a question script in the VM; returns its exit code.
q_exec() {
  local id=$1 phase=$2 seed=$3 log=${4:-/dev/stdout} qd
  qd=$(q_dir "$id")
  multipass exec "$RUNNER_VM" -- env LAB_SEED="$seed" LAB_QID="$id" LAB_QDIR="/opt/lab/$qd" \
    bash "/opt/lab/$qd/$phase.sh" >>"$log" 2>&1
}

# q_params <id> <seed> -> NAME=value lines
q_params() {
  local qd; qd=$(q_dir "$1")
  multipass exec "$RUNNER_VM" -- env LAB_SEED="$2" LAB_QID="$1" LAB_QDIR="/opt/lab/$qd" \
    bash -c '. /opt/lab/lib/question.sh >/dev/null && params_dump'
}

# render <template-file> <params-file>: keep <!-- VAR=value --> blocks that match, substitute {{VAR}}.
render() {
  awk '
    NR==FNR { i=index($0,"="); if (i>1) p[substr($0,1,i-1)]=substr($0,i+1); next }
    /^<!-- [A-Z_][A-Z0-9_]*=[^ ]+ -->$/ { s=$0; sub(/^<!-- /,"",s); sub(/ -->$/,"",s); i=index(s,"=");
                                         skip = (p[substr(s,1,i-1)] != substr(s,i+1)); next }
    /^<!-- \/[A-Z_][A-Z0-9_]* -->$/ { skip=0; next }
    skip { next }
    { line=$0
      out=""
      while (match(line, /\{\{[A-Z_][A-Z0-9_]*\}\}/)) {
        k=substr(line, RSTART+2, RLENGTH-4)
        out = out substr(line, 1, RSTART-1) ((k in p) ? p[k] : "{{" k "}}")
        line = substr(line, RSTART+RLENGTH)
      }
      print out line }
  ' "$2" "$1"
}

# Seeds that cover every value of the variant param (FAULT or MODE), at least $2 seeds.
variant_seeds() {   # variant_seeds <id> <min>
  local id=$1 min=${2:-2} qd
  qd=$(q_dir "$id")
  # shellcheck disable=SC2016  # runs inside the VM
  multipass exec "$RUNNER_VM" -- env LAB_QID="$id" LAB_QDIR="/opt/lab/$qd" MIN="$min" bash -c '
    seen=" "; out=""; n=0
    for s in $(seq 1 40); do
      v=$(LAB_SEED=$s bash -c ". /opt/lab/lib/question.sh >/dev/null && echo \${FAULT:-}\${MODE:-}")
      if [[ $seen != *" $v "* ]] || (( n < MIN )); then
        [[ $seen == *" $v "* ]] || seen="$seen$v "
        out="$out $s"; n=$((n+1))
      fi
    done
    echo $out'
}
