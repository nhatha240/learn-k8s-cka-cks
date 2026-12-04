# shellcheck shell=bash
# Session = practice (1 task) or exam (16-17 tasks). An exam sets up ONE task at a time: moving to another task
# submits the current one (graded, then cleaned up), so the cluster never carries more than one task's load.
# $SESSION_DIR/tasks: lines "<n> <id> <seed>";  $SESSION_DIR/info: KEY=value (current = task being worked on)
# $SESSION_DIR/submitted: task numbers already graded+cleaned;  $SESSION_DIR/scores: "<n> <id> <domain> <w> <x> <y> <pts>"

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
session_setup() {
  local n id seed failed=0
  while read -r n id seed; do
    printf '  setup %2s/%s %-34s' "$n" "$(session_count)" "$id"
    q_exec "$id" cleanup "$seed" "$SESSION_DIR/logs/$n.setup.log" || true
    if q_exec "$id" setup "$seed" "$SESSION_DIR/logs/$n.setup.log"; then echo " ok"
    else echo " FAILED (see $SESSION_DIR/logs/$n.setup.log)"; failed=1; fi
  done <"$SESSION_DIR/tasks"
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

task_submitted() { grep -qx "$1" "$SESSION_DIR/submitted" 2>/dev/null; }

# score_write <n> <x> <y>: (re)write the score line of task n
score_write() {
  local n=$1 x=$2 y=$3 id seed w pts sf="$SESSION_DIR/scores"
  read -r id seed <<<"$(session_task "$n")"
  w=$(q_meta "$id" weight)
  pts=$(awk -v w="$w" -v x="$x" -v y="$y" 'BEGIN{printf "%.1f", (y>0? w*x/y : 0)}')
  touch "$sf"; grep -v "^$n " "$sf" >"$sf.tmp" || true
  echo "$n $id $(q_meta "$id" domain) $w $x $y $pts" >>"$sf.tmp"
  sort -n "$sf.tmp" >"$sf"; rm -f "$sf.tmp"
}
# grade_task <n>: run check.sh, keep its output in grade/<n>.txt, record the score
grade_task() {
  local n=$1 x y
  mkdir -p "$SESSION_DIR/grade"
  grade_one "$n" 3>"$SESSION_DIR/score.tmp" >"$SESSION_DIR/grade/$n.txt"
  read -r x y <"$SESSION_DIR/score.tmp"
  score_write "$n" "$x" "$y"
}
# exam_open <n>: set up task n (fresh) and make it the current task
exam_open() {
  local n=$1 id seed
  read -r id seed <<<"$(session_task "$n")"
  log "setting up task $n"
  q_exec "$id" cleanup "$seed" "$SESSION_DIR/logs/$n.setup.log" || true
  q_exec "$id" setup "$seed" "$SESSION_DIR/logs/$n.setup.log" || { warn "setup of task $n failed (see $SESSION_DIR/logs/$n.setup.log)"; return 1; }
  session_set current "$n"
}
# exam_submit <n>: grade task n, clean it up, mark it submitted
exam_submit() {
  local n=$1 id seed
  read -r id seed <<<"$(session_task "$n")"
  log "submitting task $n"
  grade_task "$n"
  q_cleanup "$id" "$seed" "$SESSION_DIR/logs/$n.cleanup.log" || warn "cleanup of task $n failed (see $SESSION_DIR/logs/$n.cleanup.log)"
  echo "$n" >>"$SESSION_DIR/submitted"
}

session_cleanup() {
  local n id seed
  session_active || return 0
  while read -r n id seed; do
    task_submitted "$n" && continue                       # already cleaned when it was submitted
    [[ $(session_get mode) == exam && $n != "$(session_get current)" ]] && continue   # never set up
    printf '  cleanup %-34s' "$id"
    if q_cleanup "$id" "$seed" "$SESSION_DIR/logs/$n.cleanup.log"; then echo " ok"; else echo " FAILED"; fi
  done <"$SESSION_DIR/tasks"
}
