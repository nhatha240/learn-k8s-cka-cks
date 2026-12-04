# shellcheck shell=bash
# Multipass helpers and cluster topology. Every VM name starts with "lab-".

SNAPSHOT_NAME="${SNAPSHOT_NAME:-clean}"

cluster_nodes() {               # cluster_nodes <lab-main|lab-upgrade>
  case "$1" in
    lab-main)    echo "lab-main-cp lab-main-w1 lab-main-w2" ;;
    lab-upgrade) echo "lab-upg-cp lab-upg-w1" ;;
    *) die "unknown cluster: $1 (expected lab-main or lab-upgrade)" ;;
  esac
}
cluster_cp()  { cluster_nodes "$1" | awk '{print $1}'; }
all_clusters() { echo "lab-main lab-upgrade"; }
all_nodes()   { local c; for c in $(all_clusters); do cluster_nodes "$c"; done | tr '\n' ' '; }

# VM sizing scales with host RAM. 16 GB host -> CP 3G, others 2G.
vm_mem() {
  local node=$1 gb; gb=$(host_mem_gb)
  if [[ $node == *-cp ]]; then
    if (( gb >= 24 )); then echo 4G; else echo 3G; fi
  else
    if (( gb >= 24 )); then echo 3G; else echo 2G; fi
  fi
}
vm_cpus() {   # CP gets 3 vCPUs when the host has >= 8 threads (control plane boot is CPU-bound)
  local t; t=$(sysctl -n hw.ncpu 2>/dev/null || nproc)
  if [[ $1 == *-cp ]] && (( t >= 8 )); then echo 3; else echo 2; fi
}
vm_disk() { echo 20G; }

vm_exists() { multipass info "$1" >/dev/null 2>&1; }
# The multipass daemon answers at all. When it does not, "no such VM" answers are meaningless.
mp_daemon_ok() { multipass list --format csv </dev/null 2>/dev/null | cat >/dev/null; [[ ${PIPESTATUS[0]} == 0 ]]; }
need_daemon() {
  mp_daemon_ok || die "the multipass daemon does not answer ('multipass list' fails). Restart it, then retry:
     macOS: sudo launchctl kickstart -k system/com.canonical.multipassd   Linux: sudo snap restart multipass
   (restarting the daemon shuts the lab VMs down cleanly; 'lab up' starts them again)"
}
vm_state()  {
  local j; j=$(multipass info "$1" --format json 2>/dev/null) || { echo Missing; return; }
  jq -r --arg n "$1" '.info[$n].state // "Missing"' <<<"$j"
}
vm_ip()     { multipass info "$1" --format json | jq -r --arg n "$1" '.info[$n].ipv4[0]'; }

# Run a command in a VM. Prefer ssh with the lab key: `multipass exec` keeps one host core busy for the whole
# command (starving the VMs on small laptops), and on macOS 1.17 it hangs forever when stdout is /dev/null.
# Falls back to multipass exec (through a pipe) before the lab key is installed.
vm_cached_ip() { awk -v n="$1" '$2==n {print $1; exit}' "$LAB_HOME/hosts" 2>/dev/null; }
vm_ssh() {
  local n=$1 ip; shift
  ip=$(vm_cached_ip "$n")
  [[ -n $ip ]] || ip=$(vm_ip "$n" 2>/dev/null)      # not cached yet: ask multipass (works even when its ssh does not)
  [[ $ip =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ && -f $LAB_HOME/id_ed25519 ]] || return 255
  ssh -i "$LAB_HOME/id_ed25519" -o BatchMode=yes -o ConnectTimeout=8 -o LogLevel=ERROR \
      -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
      -o ServerAliveInterval=15 -o ServerAliveCountMax=4 \
      "ubuntu@$ip" "$(printf '%q ' "$@")" </dev/null
}
mp_exec() {
  local n=$1 rc=0; shift
  vm_ssh "$n" "$@" || rc=$?
  (( rc != 255 )) && return $rc
  multipass exec "$n" -- "$@" </dev/null | cat; return "${PIPESTATUS[0]}"   # never eat a caller's while-read input
}
vm_exec()   { local n=$1; shift; mp_exec "$n" "$@"; }

# Copy a file host<->VM: vm_copy <src> <dst>, one side written as "<node>:<path>" (like multipass transfer).
# scp with the lab key first (multipassd's own ssh can break, e.g. after the Mac sleeps, while plain ssh works);
# multipass transfer only before the key is installed or when scp fails.
vm_copy() {
  local src=$1 dst=$2 node ip from to
  if [[ $src == lab-*:* ]]; then node=${src%%:*}; else node=${dst%%:*}; fi
  ip=$(vm_cached_ip "$node"); [[ -n $ip ]] || ip=$(vm_ip "$node" 2>/dev/null)
  if [[ $ip =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ && -f $LAB_HOME/id_ed25519 ]]; then
    from=$src; to=$dst
    [[ $src == "$node":* ]] && from="ubuntu@$ip:${src#*:}"
    [[ $dst == "$node":* ]] && to="ubuntu@$ip:${dst#*:}"
    scp -q -i "$LAB_HOME/id_ed25519" -o BatchMode=yes -o ConnectTimeout=8 -o LogLevel=ERROR \
        -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null "$from" "$to" </dev/null && return 0
  fi
  multipass transfer "$src" "$dst"
}
vm_sudo()   { local n=$1; shift; mp_exec "$n" sudo "$@"; }

# Copy the repo's node scripts + versions.env into /opt/lab in the VM.
vm_push_bundle() {
  local n=$1 tgz
  tgz="$(mktemp "$LAB_HOME/tmp/bundle.XXXXXX")"
  local parts=(versions.env cluster lib)
  [[ -d $LAB_ROOT/questions ]] && parts+=(questions)
  COPYFILE_DISABLE=1 tar --no-xattrs --no-fflags -C "$LAB_ROOT" -czf "$tgz" "${parts[@]}"
  vm_copy "$tgz" "$n:/tmp/lab-bundle.tgz"
  rm -f "$tgz"
  vm_sudo "$n" bash -c 'rm -rf /opt/lab && mkdir -p /opt/lab && tar -C /opt/lab -xzf /tmp/lab-bundle.tgz && rm /tmp/lab-bundle.tgz'
}
