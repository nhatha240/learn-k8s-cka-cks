# k8s-exam-lab: CKA/CKS exam simulator

A local exam simulator in the style of killer.sh. It runs real kubeadm clusters in Multipass VMs, gives timed
terminal-only tasks, and grades them automatically. The owner is a DevOps engineer who also manages **production**
clusters on the same Mac, so lab isolation is the #1 requirement.

**This is a product to share, not a personal setup.** Anyone can clone the public GitHub repo and run it on their own
machine (macOS Intel/Apple Silicon first, Linux supported): `make install && lab up && lab web`. The **local web UI**
(Vietnamese labels: timer, task list, web terminal into the CP VM, grade button, history) is the main interface.
The CLI is the engine underneath it. So never assume the owner's machine, username, RAM or tools; detect and
explain. `lab doctor` checks prerequisites and prints the install commands. Each user gets their own clusters.
Talk to the user in Vietnamese. Code, task.md and comments are in English. README and solution.md explanations are in Vietnamese.

## Safety rules (non-negotiable)
- NEVER read, modify or use `~/.kube/config` or any existing kube context. Do not run kubectl/helm
  without `KUBECONFIG=$HOME/.k8s-exam-lab/kubeconfig` set explicitly.
- Every setup/check/cleanup/solution script sources `lib/safety.sh` first. It exports KUBECONFIG to the lab file
  and aborts unless the current context starts with `lab-`.
- No `curl | bash` from unpinned URLs. Every version (Kubernetes, CNI, charts, Falco, Trivy, kube-bench, gVisor,
  Gateway API CRDs, ttyd, ...) is pinned in `versions.env` only. Never hardcode a version anywhere else.
- Nothing is installed system-wide on the host except the CLI prerequisites below. Everything else lives inside VMs.
- Never commit secrets, kubeconfigs, or `~/.k8s-exam-lab/` contents.

## Host prerequisites (any macOS, Intel or Apple Silicon)
```
brew install --cask multipass   # needs sudo: the user runs it as `! brew install --cask multipass`
brew install jq                 # + shellcheck for contributors. kubectl/helm/yq NOT needed on the host
make install                    # links bin/lab into ~/.local/bin
```
- Machine-independent: never hardcode absolute paths or usernames. Use `$HOME`, and resolve the repo root from
  the script location.
- Detect arch with `uname -m` (`x86_64` → amd64, `arm64` → arm64) and use it for every binary download
  (containerd, crictl, helm, trivy, gVisor, kube-bench). Checksums for both arches go in `versions.env`.
- Size the VMs from host RAM (`sysctl -n hw.memsize`). With 16 GB, lab-upgrade only starts when the exam
  needs it.
- Machine-local state lives in `~/.k8s-exam-lab/` (kubeconfig, session state, ssh keys). It is NOT in git.
  On a new machine run `make prereq && lab up` to rebuild it. `history/` (exam results JSON) IS in git so progress syncs.

## Decisions (agreed with the user, 2026-12-03)
- VM tool: **Multipass** (native `snapshot`/`restore`; snapshots need stopped VMs). Ubuntu 24.04 images.
- Exam Kubernetes version: **v1.37** for both CKA and CKS (LF pages, 2026-11-25).
  Domain weights match the spec below.
- `lab-main`: v1.37, 1 CP + 2 workers, **Cilium** (kube-proxy replacement, Ingress + Gateway API, WireGuard for
  the CKS encryption task), containerd, metrics-server, local-path-provisioner. No ingress-nginx (retired 2026-03).
- `lab-upgrade`: v1.36, 1 CP + 1 worker, **Calico**. Used for upgrade, etcd and CNI tasks. Started on demand.
- Hosts under 24 GB (decided with the user 2026-12-04): `lab exam` leaves out lab-upgrade questions, because 5 VMs
  under exam load exhaust a 16 GB Mac (swap full, VM network drops, multipassd ssh breaks). `lab practice` still runs
  them one at a time. `LAB_EXAM_UPGRADE=1` forces them in. `LAB_HOST_MEM_GB` fakes the RAM size for tests.
- Make, not Task. The CLI is bash: `bin/lab`. `make install` symlinks it to `~/.local/bin/lab` (no sudo).
- Distribution: public GitHub repo + local web UI (decided 2026-12-03). No hosted service.
- Git repo uses the **SHA-256 object format** (the GitHub repo was created that way). Clone normally. Do not
  re-init as SHA-1.

## Architecture
- `bin/lab` (host, bash 3.2-compatible: no assoc arrays, no `${x,,}`, no mapfile) drives Multipass.
- Every question script runs **inside `lab-main-cp`** as user ubuntu (`lib/runner.sh` → `multipass exec`). That VM has
  kubectl/helm, the merged lab kubeconfig (contexts `lab-main`, `lab-upgrade`) and ssh to every lab node
  (`on_node <node> <cmd>` runs as root). `vm_push_bundle` copies versions.env, cluster/, lib/ and questions/ to `/opt/lab`.
- Question scripts start with `. /opt/lab/lib/question.sh`. It loads safety.sh (hostname lab-*-cp, context lab-*,
  API server must be a lab VM), assert.sh (check/finish + predicates), params.sh, versions.env (`IMG_*`), and the
  question's params.sh. Always use `k` (kubectl with an explicit --context), never bare kubectl.
- Session state lives in `~/.k8s-exam-lab/session/` (tasks, rendered params, logs).
- Host→VM commands go through `mp_exec` (lib/vm.sh): **ssh with the lab key** to the IP cached in
  `~/.k8s-exam-lab/hosts`, with a fallback to `multipass exec` before the key exists. Never call `multipass exec`
  directly. On macOS 1.17 the client burns a full host core for the whole command, and it **hangs forever when
  stdout is /dev/null**.
- Laptop CPU contention (other apps + VMs) can starve the CP. kube-apiserver/etcd liveness probes are relaxed via
  `cluster/kubeadm-patches/`. Every phase has a watchdog (`LAB_PHASE_TIMEOUT`, 600s). Selftest reports `INFRA`
  instead of FAIL when the API is unhealthy. If a CP gets stuck in an overload loop, `lab restore` recovers it.
- Exam mode lives in `lib/exam.sh`: `exam_pick` (awk, seeded) fills per-domain quotas by largest remainder, max one
  question per `exclusive:` group. The first `lab grade` of a session writes `history/<ts>-<mode>-<exam>.json`.
- Web UI: `lab web` → `web/server.py` (python3 stdlib only, binds 127.0.0.1, per-run token + Host check, strict CSP).
  It reads session files and runs `bin/lab` for every action (one background job at a time). Static files in
  `web/static/` (no build step, no CDN). Terminal = ttyd (pinned in versions.env) as systemd unit `lab-ttyd` in
  lab-main-cp, installed by `cluster/node/terminal.sh`, which `lab web` re-runs every time (snapshots roll it back).
  It copies files to /tmp instead of pushing /opt/lab, so it never disturbs a running session. ttyd has no auth, so
  it is served only under a secret path `/<token>/` (`~/.k8s-exam-lab/ttyd-token`, 0600): blocks DNS-rebinding
  pages and pods on the Multipass network. Never expose ttyd on `/`.
- `exam_pick` uses its own Park-Miller PRNG, not awk srand/rand (they differ between BSD awk, gawk and mawk).
- `lab up` runs `cluster/node/tune.sh` on every node: masks unattended-upgrades/apt timers/snapd/multipathd
  (unattended-upgrade alone took ~470 MB on a worker mid-exam) and pre-pulls every `IMG_*` on the workers. Falco is
  installed but OFF by default; the 3 Falco questions start it in setup and stop it in cleanup. Re-snapshot after.
- `disruptive: true` in meta.yaml = the task breaks a shared component (controller-manager, scheduler, CoreDNS, a
  worker kubelet). Exams pick at most one and set it up LAST; otherwise every later setup waits for pods that cannot
  start (this, not RAM, broke the first 17-task exams). Measured 2026-12-04 on 16 GB: a full CKA exam sets up in
  ~50 s and leaves ~1.35 GB free per 2 GB worker.
- No free points (killer.sh-style, decided 2026-12-04): after each setup, session_setup runs check.sh once
  (LAB_WAIT_MAX=3) and stores the sub-checks that already pass in session/baseline/N.txt. At grading they are sent
  as LAB_BASELINE; lib/assert.sh counts them only when every other sub-check passes. Untouched exam: ~4% (was 23%).
- Fixed exam sets: `lab exam cka|cks --set A|B` = fixed seeds (exam_set_seed; CKA 115/143, CKS 103/151, chosen for
  minimal overlap). `lab restart` ends the session and sets the same exam/practice up again. Web UI: set picker,
  "Làm lại từ đầu" button, a notepad under the terminal (localStorage per session).
- `make test` = host-only tests (tests/exam.sh + web/test_server.py). No VMs needed.
- Known gotchas: macOS tar needs `COPYFILE_DISABLE=1 --no-xattrs`. Snap-confined multipass on Linux can't read
  host /tmp, so use `$LAB_HOME/tmp`. With pipefail, `cmd | awk '{...; exit}'` dies of SIGPIPE.
  Don't use 192.168.0.0/16 for pods (overlaps Multipass).

## Anti-memorization (user requirement)
Questions must not be passable from memory:
1. `params.sh` per question (`param NAME pick|int|word|hex|sample ...`, `derive NAME value`) + `--seed N`. Names, namespaces, ports, labels, paths, target nodes, replicas,
   users/SAs are generated by `lib/params.sh`. `task.md`/`solution.md` are templates: `{{VAR}}`, and
   `<!-- FAULT=x -->...<!-- /FAULT -->` blocks are shown only for the matching variant. setup/check/solution get values via env.
   The same seed gives the same exam.
2. Fault scenarios vary per seed (broken kubelet, static pod, CoreDNS, CNI: a different breakage each time).
3. Routing rules vary (HTTPRoute/Ingress hosts, paths, headers, weights; NetworkPolicy allow/deny direction).
4. `check.sh` grades **behavior** (real curl through routes, pod-to-pod connectivity, `kubectl auth can-i`),
   never by diffing YAML.
5. Solutions are locked until `lab grade` (or `--force`).
6. `lab selftest` runs every question with seeds chosen to cover every FAULT/MODE value.
- Namespaces a question creates must come from `lab_ns` (label `lab-question=<id>`). Selftest fails on leftovers.
- Node-level faults back up originals to `/root/lab-backup/<id>/` on the node. cleanup.sh restores them and waits
  until the node/component is healthy again.

## Question format: `questions/<cka|cks>/<id>/`
`meta.yaml` (id, exam, domain, weight, difficulty 1-3, context, requires, time_estimate; optional exclusive, restore,
disruptive), `params.sh`,
`task.md`, `setup.sh` (idempotent), `check.sh` (exit 0/1, names the failed sub-check, prints `SCORE x/y`),
`solution.md` (steps + Vietnamese explanation), `solution.sh`, `cleanup.sh`. Use helpers from `lib/assert.sh`.
A question ships only if `lab selftest` passes: setup→check FAILS, solution→check PASSES, cleanup→resources gone.
Targets: ≥40 CKA and ≥35 CKS, spread by the official weights.
- CKA: Troubleshooting 30, Cluster Arch/Install/Config 25, Services & Networking 20, Workloads & Scheduling 15,
  Storage 10.
- CKS: Cluster Setup 15, Cluster Hardening 15, System Hardening 10, Microservice Vulns 20, Supply Chain 20,
  Monitoring/Logging/Runtime 20.

## CLI
`lab up|down|snapshot|restore|exam cka|cks [--seed N]|task N|flag N|time|grade|solution N [--force]|practice <id|domain>|stats|selftest [id]|web`.
Pass marks: CKA 66%, CKS 67%. An exam has 16-17 questions and lasts 2h.

## Quality gates
- `make lint` = shellcheck clean on all `*.sh` and `bin/lab`.
- Run selftest for every question you touch before calling it done. Report failures honestly.

## Stage status (update this as work progresses)
- [x] 0. Host check, plan approved, multipass + yq installed
- [x] 1. Clusters up + clean snapshots (2026-12-03, Apple Silicon 16 GB): lab-main v1.37.3 (Cilium) and lab-upgrade
  v1.36.7 (Calico) built by `lab up`, snapshot `clean` for both.
- [x] 2. 10 CKA questions passing selftest (2026-12-03; every FAULT/MODE variant covered)
- [x] 3. Full CKA bank (2026-12-04): all 40 questions pass `lab selftest` (every FAULT/MODE variant). Fixes found by
  the run: kubeadm-upgrade (wait for the API after the kubelet restart), crashloop-app (ignore terminating pods),
  storageclass-default (WaitForFirstConsumer: wait for Bound), and a random SAFETY ABORT in lib/safety.sh
  (`kubectl ... | grep -q` under pipefail). Host->VM copies now use scp (`vm_copy`): multipassd's own ssh broke
  ("No route to host") while plain ssh kept working.
- [x] 4. CKS bank (2026-12-04): all 35 questions pass `lab selftest` (every FAULT/MODE variant); counts 5/5/4/7/7/7
  match the 15/15/10/20/20/20 weights. CKS tools installed on lab-main by `lab up` (cluster/node/cks-tools.sh:
  falco 0.45.2 modern_ebpf + gVisor (runsc, shim AND gvisor-bin/ sidecars) + strace + bzip2 on workers, trivy + DB on
  the CP, kube-bench everywhere) and saved in the `clean` snapshot. Falco's default output includes container_id
  and k8s_pod_name. Use `pgrep -af '^<name> '`: plain pgrep matches only 15 chars (kube-controller-manager never).
- [x] 5. Exam mode + grading + stats (2026-12-03): `lab exam|time|flag|stats`, domain breakdown, pass/fail,
  history JSON. Covered by `make test`. Not yet run as a full 17-task exam on the cluster.
- [x] 6. Web UI (2026-12-03): `lab web`. Checked in Chrome (1440/1280/375, light + dark) against a fake session
  with the real ttyd terminal. Not yet driven through a real `exam` → `grade` → `end` cycle.
