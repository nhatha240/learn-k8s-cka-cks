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
vm_state()  {
  local j; j=$(multipass info "$1" --format json 2>/dev/null) || { echo Missing; return; }
  jq -r --arg n "$1" '.info[$n].state // "Missing"' <<<"$j"
}
vm_ip()     { multipass info "$1" --format json | jq -r --arg n "$1" '.info[$n].ipv4[0]'; }

vm_exec()   { local n=$1; shift; multipass exec "$n" -- "$@"; }
vm_sudo()   { local n=$1; shift; multipass exec "$n" -- sudo "$@"; }

# Copy the repo's node scripts + versions.env into /opt/lab in the VM.
vm_push_bundle() {
  local n=$1 tgz
  tgz="$(mktemp "$LAB_HOME/tmp/bundle.XXXXXX")"
  local parts=(versions.env cluster lib)
  [[ -d $LAB_ROOT/questions ]] && parts+=(questions)
  COPYFILE_DISABLE=1 tar --no-xattrs -C "$LAB_ROOT" -czf "$tgz" "${parts[@]}"
  multipass transfer "$tgz" "$n:/tmp/lab-bundle.tgz"
  rm -f "$tgz"
  vm_sudo "$n" bash -c 'rm -rf /opt/lab && mkdir -p /opt/lab && tar -C /opt/lab -xzf /tmp/lab-bundle.tgz && rm /tmp/lab-bundle.tgz'
}
