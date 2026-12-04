# shellcheck shell=bash
# Exam mode: question picker, timer, flags, history and stats. Sourced by bin/lab (bash 3.2 compatible).

HISTORY_DIR="${LAB_HISTORY_DIR:-$LAB_ROOT/history}"   # override only for tests
EXAM_DURATION=7200   # 2h

exam_domains() {   # exam_domains <cka|cks> -> "domain weight" lines (official curriculum weights)
  case $1 in
    cka) printf '%s\n' "troubleshooting 30" "cluster-architecture 25" "services-networking 20" \
                       "workloads-scheduling 15" "storage 10" ;;
    cks) printf '%s\n' "cluster-setup 15" "cluster-hardening 15" "system-hardening 10" \
                       "microservice-vulnerabilities 20" "supply-chain-security 20" "monitoring-logging-runtime 20" ;;
    *) die "unknown exam: $1 (expected cka or cks)" ;;
  esac
}
# Hosts under 24 GB cannot run lab-main and lab-upgrade together under exam load (5 VMs: swap fills up, VM
# networking drops). There, exams leave out lab-upgrade questions; `lab practice` still runs them one at a time.
# Fixed sets (LAB_EXAM_SET) always leave them out, so set A/B is the same exam on every machine.
exam_skip_upgrade() { [[ -n ${LAB_EXAM_SET:-} ]] && return 0; [[ ${LAB_EXAM_UPGRADE:-} != 1 ]] && (( $(host_mem_gb) < 24 )); }

# Fixed exam sets, like a simulator's "A" and "B" sessions: a set is a fixed seed over the lab-main questions only
# (see exam_skip_upgrade), chosen so A and B overlap as little as the bank allows (CKA 5/17, CKS 4/16).
# Same set = same tasks and values on every machine.
exam_set_seed() {
  case "$1:$2" in cka:A) echo 115 ;; cka:B) echo 143 ;; cks:A) echo 103 ;; cks:B) echo 151 ;; *) return 1 ;; esac
}

exam_size()      { case $1 in cka) echo 17 ;; cks) echo 16 ;; esac; }
exam_pass_mark() { case $1 in cka) echo 66 ;; cks) echo 67 ;; esac; }

# exam_pick <exam> <seed> -> "<id> <task-seed>" lines, in exam order.
# Per-domain quota by largest remainder; at most one question per `exclusive:` group;
# a domain without enough questions is topped up from the rest of the pool.
exam_pick() {
  local exam=$1 seed=$2 size id pool
  size=$(exam_size "$exam")
  local skip=0; exam_skip_upgrade && skip=1
  pool=$(for id in $(q_all "$exam"); do
    (( skip )) && [[ $(q_meta "$id" context) == lab-upgrade ]] && continue
    printf '%s %s %s %s\n' "$id" "$(q_meta "$id" domain)" "$(q_meta "$id" exclusive)" "$(q_meta "$id" disruptive)"
  done)
  [[ -n $pool ]] || die "no $exam questions in the bank yet"
  { exam_domains "$exam" | sed 's/^/D /'; printf '%s\n' "$pool" | sed 's/^/Q /'; } |
  awk -v seed="$seed" -v size="$size" '
    $1=="D" { nd++; dn[nd]=$2; dw[nd]=$3; wsum+=$3; next }
    $1=="Q" { nq++; qid[nq]=$2; qd[nq]=$3; qx[nq]=($4=="" ? "-" : $4); qb[nq]=($5=="true"); next }
    END {
      rs = seed % 2147483646 + 1                              # own PRNG: srand/rand differ between awks
      for (i=1; i<=nq; i++) r[i]=rnd()                        # one shuffle for the whole pool
      for (i=1; i<=nq; i++) ord[i]=i
      for (i=2; i<=nq; i++) { k=ord[i]; j=i-1; while (j>0 && r[ord[j]]>r[k]) { ord[j+1]=ord[j]; j-- } ord[j+1]=k }
      got=0                                                   # quotas: floor + largest remainders
      for (d=1; d<=nd; d++) { e=size*dw[d]/wsum; q[d]=int(e); rem[d]=e-q[d]; got+=q[d] }
      while (got<size) { b=0; for (d=1; d<=nd; d++) if (!(d in used) && (b==0 || rem[d]>rem[b])) b=d; if (b==0) break; q[b]++; used[b]=1; got++ }
      n=0
      for (d=1; d<=nd; d++) for (i=1; i<=nq && q[d]>0; i++) { k=ord[i]; if (qd[k]==dn[d]) take(k, d) }
      for (i=1; i<=nq && n<size; i++) take(ord[i], 0)          # top-up
      for (i=1; i<=n; i++) s[i]=rnd()                          # mix domains in the final order
      for (i=1; i<=n; i++) o2[i]=i
      for (i=2; i<=n; i++) { k=o2[i]; j=i-1; while (j>0 && s[o2[j]]>s[k]) { o2[j+1]=o2[j]; j-- } o2[j+1]=k }
      for (i=1; i<=n; i++) printf "%s %d\n", qid[pick[o2[i]]], 1 + int(rnd()*99999)
    }
    # Park-Miller minimal standard LCG: products stay below 2^46, exact in every awk (doubles).
    function rnd() { rs = (rs * 16807) % 2147483647; return rs / 2147483647 }
    function take(k, d) {
      if ((k in picked) || n>=size) return
      if (qx[k]!="-" && (qx[k] in xused)) return
      if (qb[k] && nb>0) return                                # at most one task that breaks a shared component
      picked[k]=1; if (qx[k]!="-") xused[qx[k]]=1; if (qb[k]) nb++
      n++; pick[n]=k; if (d>0) q[d]--
    }'
}

cmd_exam() {
  local exam=${1:-} seed="" set="" id tseed
  [[ $exam == cka || $exam == cks ]] || die "usage: lab exam cka|cks [--seed N | --set A|B]"
  shift
  while [[ $# -gt 0 ]]; do
    case $1 in
      --seed) seed=${2:-}; shift 2 ;;
      --set)  set=${2:-}; seed=$(exam_set_seed "$exam" "$set") || die "--set must be A or B"; export LAB_EXAM_SET=$set; shift 2 ;;
      *) die "usage: lab exam cka|cks [--seed N | --set A|B]" ;;
    esac
  done
  seed=${seed:-$(( (RANDOM << 15 | RANDOM) % 100000 ))}
  [[ $seed =~ ^[0-9]+$ ]] || die "--seed must be a number"
  local picks; picks=$(exam_pick "$exam" "$seed")
  if exam_skip_upgrade; then
    warn "this machine has $(host_mem_gb) GB RAM: questions that need the lab-upgrade cluster are left out of exams"
    warn "(practice them one by one with 'lab practice <id>', or force them with LAB_EXAM_UPGRADE=1)"
  fi
  if session_active; then log "cleaning up the previous session"; session_cleanup; fi
  # shellcheck disable=SC2046
  ensure_clusters $(awk '{print $1}' <<<"$picks")
  bundle_push
  session_new exam
  session_set exam "$exam"; session_set seed "$seed"; [[ -n $set ]] && session_set set "$set"
  log "exam $exam (seed $seed): $(wc -l <<<"$picks" | tr -d ' ') tasks - setting up, this takes a while"
  while read -r id tseed; do session_add "$id" "$tseed"; done <<<"$picks"
  session_setup || die "setup failed - see $SESSION_DIR/logs/ ('lab end' cleans up)"
  session_set started "$(date +%s)"; session_set deadline $(( $(date +%s) + EXAM_DURATION ))
  echo; ok "exam started: 2h from now. Pass mark $(exam_pass_mark "$exam")%"
  echo "  lab task [n]  |  lab flag <n>  |  lab time  |  lab grade  |  lab end"
}

# restart: throw the current session away and set the same tasks up again from scratch (same seed / set / question).
cmd_restart() {
  session_active || die "no active session to restart"
  local mode exam seed set id
  mode=$(session_get mode); exam=$(session_get exam); seed=$(session_get seed); set=$(session_get set)
  read -r id _ <<<"$(session_task 1)"
  [[ $mode == practice ]] && seed=$(awk '$1==1 {print $3}' "$SESSION_DIR/tasks")
  log "restarting the $mode session from scratch"
  cmd_end
  if [[ $mode == exam ]]; then
    if [[ -n $set ]]; then cmd_exam "$exam" --set "$set"; else cmd_exam "$exam" --seed "$seed"; fi
  else
    cmd_practice "$id" --seed "$seed"
  fi
}

fmt_dur() { local s=${1#-}; printf '%d:%02d:%02d' $((s/3600)) $((s%3600/60)) $((s%60)); }

cmd_time() {
  session_active || die "no active session"
  local dl; dl=$(session_get deadline)
  [[ -n $dl ]] || { echo "practice session: no time limit"; return; }
  local left=$(( dl - $(date +%s) ))
  if (( left > 0 )); then echo "time left: $(fmt_dur "$left")"
  else echo "${C_R}time is up${C_0} ($(fmt_dur "$left") over) - run 'lab grade'"; fi
}

task_flagged() { grep -qx "$1" "$SESSION_DIR/flags" 2>/dev/null; }
cmd_flag() {
  session_active || die "no active session"
  local n=${1:-}
  if [[ -z $n ]]; then echo "flagged: $(tr '\n' ' ' <"$SESSION_DIR/flags" 2>/dev/null)"; return; fi
  [[ -n $(session_task "$n") ]] || die "no task $n in this session"
  touch "$SESSION_DIR/flags"
  if task_flagged "$n"; then grep -vx "$n" "$SESSION_DIR/flags" >"$SESSION_DIR/flags.tmp" || true; mv "$SESSION_DIR/flags.tmp" "$SESSION_DIR/flags"; echo "task $n unflagged"
  else echo "$n" >>"$SESSION_DIR/flags"; echo "task $n flagged"; fi
}

# Per-domain summary + pass/fail for the scores file written by cmd_grade.
grade_summary() {   # grade_summary <scores-file> <exam>
  local sf=$1 exam=$2 pct mark
  echo
  awk '{ w[$3]+=$4; p[$3]+=$7 } END { for (d in w) printf "  %-30s %6.1f / %3d  (%d%%)\n", d, p[d], w[d], (w[d]>0? 100*p[d]/w[d] : 0) }' "$sf" | sort
  pct=$(awk '{ w+=$4; p+=$7 } END { printf "%d", (w>0? 100*p/w : 0) }' "$sf")
  [[ -n $exam ]] || return 0
  mark=$(exam_pass_mark "$exam")
  if (( pct >= mark )); then printf '\n%sPASS%s  %s%% (pass mark %s%%)\n' "$C_G" "$C_0" "$pct" "$mark"
  else printf '\n%sFAIL%s  %s%% (pass mark %s%%)\n' "$C_R" "$C_0" "$pct" "$mark"; fi
}

# history/<timestamp>-<mode>-<exam>.json: the first grade of each session (later re-grades are not recorded).
history_save() {   # history_save <scores-file>
  local sf=$1 mode exam seed started now f
  mode=$(session_get mode); exam=$(session_get exam); seed=$(session_get seed); started=$(session_get started)
  local set; set=$(session_get set)
  now=$(date +%s)
  [[ -n $exam ]] || exam=$(q_meta "$(session_task 1 | awk '{print $1}')" exam)
  mkdir -p "$HISTORY_DIR"
  f="$HISTORY_DIR/$(date -u +%Y%m%d-%H%M%S)-$mode-$exam.json"
  awk '{ printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\n", $1, $2, $3, $4, $5, $6, $7 }' "$sf" |
  jq -R -s --arg mode "$mode" --arg exam "$exam" --arg seed "$seed" --arg set "$set" --arg k8s "$K8S_VERSION" \
     --argjson started "${started:-null}" --argjson graded "$now" --argjson mark "$(exam_pass_mark "$exam")" '
    [split("\n")[] | select(length>0) | split("\t")
     | {n:(.[0]|tonumber), id:.[1], domain:.[2], weight:(.[3]|tonumber), checks_ok:(.[4]|tonumber),
        checks:(.[5]|tonumber), points:(.[6]|tonumber)}] as $t
    | ($t|map(.weight)|add) as $max | ($t|map(.points)|add) as $tot
    | {mode:$mode, exam:$exam, seed:($seed|if .=="" then null else tonumber end), set:(if $set=="" then null else $set end), k8s:$k8s,
       started:$started, graded:$graded,
       duration_s:(if $started then $graded-$started else null end),
       total:$tot, max:$max, percent:(if $max>0 then ($tot*1000/$max|floor)/10 else 0 end),
       pass_mark:$mark, passed:(if $mode!="exam" then null elif $max>0 then ($tot*100/$max) >= $mark else false end),
       tasks:$t}' >"$f"
  ok "result saved: ${f#"$LAB_ROOT"/}"
}

cmd_stats() {
  local files
  files=$(ls "$HISTORY_DIR"/*.json 2>/dev/null || true)
  [[ -n $files ]] || { echo "no results yet - run 'lab exam cka' or 'lab practice <id>' and 'lab grade'"; return; }
  # shellcheck disable=SC2086
  jq -s -r '
    def pct(a;b): if b>0 then (a*100/b|floor) else 0 end;
    (map(select(.mode=="exam")) | if length>0 then
       "EXAMS",
       (.[] | "  \(.graded|todate|.[0:10])  \(.exam|ascii_upcase)  seed \(.seed)  \(.percent)%  \(if .passed then "PASS" else "FAIL" end)  \(if .duration_s then "\(.duration_s/60|floor)m" else "" end)"),
       ""
     else empty end),
    "BY DOMAIN (all graded tasks)",
    ([.[] | .exam as $e | .tasks[] | . + {exam:$e}] | group_by(.exam + "/" + .domain)[]
      | "  \(.[0].exam)/\(.[0].domain | . + " " * (30-length))  \(pct(map(.points)|add; map(.weight)|add))%  (\(length) tasks)"),
    "",
    "WEAKEST QUESTIONS",
    ([.[] | .tasks[]] | group_by(.id) | map({id:.[0].id, n:length, p:pct(map(.points)|add; map(.weight)|add)})
      | map(select(.p<100)) | sort_by(.p) | .[0:8][] | "  \(.id | . + " " * (34-length))  \(.p)%  (\(.n)x)  -> lab practice \(.id)")
  ' $files
}
