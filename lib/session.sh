# shellcheck shell=bash
# Session = the set of tasks currently set up (practice: 1 task; exam: 16-17 tasks).
# $SESSION_DIR/tasks: lines "<n> <id> <seed>";  $SESSION_DIR/info: KEY=value

session_active() { [[ -s $SESSION_DIR/tasks ]]; }
session_get()    { awk -F= -v k="$1" '$1==k {sub(/^[^=]*=/, ""); print}' "$SESSION_DIR/info" 2>/dev/null; }
session_set()    { touch "$SESSION_DIR/info"; grep -v "^$1=" "$SESSION_DIR/info" >"$SESSION_DIR/info.tmp" || true; echo "$1=$2" >>"$SESSION_DIR/info.tmp"; mv "$SESSION_DIR/info.tmp" "$SESSION_DIR/info"; }
session_task()   { awk -v n="$1" '$1==n {print $2, $3}' "$SESSION_DIR/tasks"; }   # -> "<id> <seed>"
session_count()  { wc -l <"$SESSION_DIR/tasks" | tr -d ' '; }

session_new() {   # session_new <mode> ; then add tasks with session_add
  rm -rf "$SESSION_DIR"; mkdir -p "$SESSION_DIR/params" "$SESSION_DIR/logs"
  : >"$SESSION_DIR/tasks"
  session_set mode "$1"; session_set created "$(date +%s)"
}
session_add() {   # session_add <id> <seed>
  local n; n=$(( $(session_count) + 1 ))
  echo "$n $1 $2" >>"$SESSION_DIR/tasks"
  q_params "$1" "$2" >"$SESSION_DIR/params/$n.env"
}

# Set up every task. Prints progress; fails if any setup fails.
# Tasks marked "disruptive: true" (they break a shared component: controller-manager, scheduler, DNS, a kubelet)
# go LAST, otherwise every later setup waits for pods that can no longer start.
session_setup() {
  local n id seed failed=0
  while read -r n id seed; do
    printf '  setup %2s/%s %-34s' "$n" "$(session_count)" "$id"
    q_exec "$id" cleanup "$seed" "$SESSION_DIR/logs/$n.setup.log" || true
    if q_exec "$id" setup "$seed" "$SESSION_DIR/logs/$n.setup.log"; then
      # baseline: sub-checks that already pass now earn points only once the task is solved (see lib/assert.sh)
      mkdir -p "$SESSION_DIR/baseline"
      LAB_WAIT_MAX=3 q_exec "$id" check "$seed" "$SESSION_DIR/logs/$n.baseline.log" || true
      sed -n 's/^  ✓ //p' "$SESSION_DIR/logs/$n.baseline.log" >"$SESSION_DIR/baseline/$n.txt"
      echo " ok"
    else echo " FAILED (see $SESSION_DIR/logs/$n.setup.log)"; failed=1; fi
  done < <(while read -r n id seed; do printf '%s %s %s %s\n' "$( [[ $(q_meta "$id" disruptive) == true ]] && echo 1 || echo 0)" "$n" "$id" "$seed"; done <"$SESSION_DIR/tasks" | sort -k1,1n -k2,2n | cut -d' ' -f2-)
  return $failed
}

session_show_task() {   # session_show_task <n>
  local n=$1 id seed qd
  read -r id seed <<<"$(session_task "$n")"
  [[ -n $id ]] || die "no task $n in this session"
  qd=$(q_dir "$id")
  local flag=""; grep -qx "$n" "$SESSION_DIR/flags" 2>/dev/null && flag="  [FLAGGED]"
  printf '%s── Task %s ── %s  (%s pts, %s)%s%s\n\n' "$C_B" "$n" "$(q_meta "$id" domain)" "$(q_meta "$id" weight)" "$(q_meta "$id" time_estimate)" "$flag" "$C_0"
  render "$LAB_ROOT/$qd/task.md" "$SESSION_DIR/params/$n.env"
  echo
}

session_cleanup() {
  local n id seed
  session_active || return 0
  while read -r n id seed; do
    printf '  cleanup %-34s' "$id"; local t0; t0=$(date +%s)
    if q_cleanup "$id" "$seed" "$SESSION_DIR/logs/$n.cleanup.log"; then printf ' ok'; else printf ' FAILED'; fi
    echo " ($(( $(date +%s) - t0 ))s)"
  # disruptive tasks FIRST: while e.g. the controller-manager is broken no namespace can be deleted,
  # so every other cleanup would hang until its watchdog fires
  done < <(while read -r n id seed; do printf '%s %s %s %s\n' "$( [[ $(q_meta "$id" disruptive) == true ]] && echo 0 || echo 1)" "$n" "$id" "$seed"; done <"$SESSION_DIR/tasks" | sort -k1,1n -k2,2n | cut -d' ' -f2-)
}
