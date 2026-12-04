#!/usr/bin/env bash
# Runs INSIDE a lab-main node as root: pinned CKS tooling. Idempotent (each tool checks its own version).
#   every node : kube-bench (+ cfg) in /opt/kube-bench, wrapper /usr/local/bin/kube-bench
#   control plane: trivy, with the vulnerability DB pre-downloaded for user ubuntu
#   workers    : falco (modern_ebpf, systemd unit "falco") and gVisor (runsc + containerd runtime handler "runsc")
# Usage: cks-tools.sh <versions.env> <cp|worker>
set -euo pipefail
[[ $(hostname) == lab-main-* ]] || { echo "refusing: CKS tools go on lab-main nodes only" >&2; exit 1; }
# shellcheck source=../../versions.env
. "${1:?versions.env path}"
ROLE=${2:?role cp|worker}
ARCH=$(dpkg --print-architecture)
case $ARCH in amd64) UARCH=x86_64 TRIVY_ARCH=64bit ;; arm64) UARCH=aarch64 TRIVY_ARCH=ARM64 ;; *) echo "unsupported arch $ARCH" >&2; exit 1 ;; esac
sha() { local v="$1_SHA256_$ARCH"; echo "${!v}"; }
fetch() { curl -fsSL --retry 5 --retry-delay 3 -o "$2" "$1"; echo "$3  $2" | sha256sum -c --quiet - || { echo "checksum mismatch: $1" >&2; exit 1; }; }
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT

# --- kube-bench (all nodes) ---
if ! grep -q "$KUBE_BENCH_VERSION" /opt/kube-bench/VERSION 2>/dev/null; then
  fetch "https://github.com/aquasecurity/kube-bench/releases/download/v$KUBE_BENCH_VERSION/kube-bench_${KUBE_BENCH_VERSION}_linux_$ARCH.tar.gz" \
    "$W/kb.tgz" "$(sha KUBE_BENCH)"
  rm -rf /opt/kube-bench && mkdir -p /opt/kube-bench && tar -C /opt/kube-bench -xzf "$W/kb.tgz"
  echo "$KUBE_BENCH_VERSION" >/opt/kube-bench/VERSION
  printf '#!/bin/sh\nexec /opt/kube-bench/kube-bench --config-dir /opt/kube-bench/cfg "$@"\n' >/usr/local/bin/kube-bench
  chmod 0755 /usr/local/bin/kube-bench
fi

if [[ $ROLE == cp ]]; then
  # --- trivy ---
  if ! grep -q "$TRIVY_VERSION" <<<"$(trivy --version 2>/dev/null)"; then
    fetch "https://github.com/aquasecurity/trivy/releases/download/v$TRIVY_VERSION/trivy_${TRIVY_VERSION}_Linux-$TRIVY_ARCH.tar.gz" \
      "$W/trivy.tgz" "$(sha TRIVY)"
    tar -C "$W" -xzf "$W/trivy.tgz" trivy && install -m 0755 "$W/trivy" /usr/local/bin/trivy
  fi
  # The DB is data, not code: it is not pinned (it changes daily). Pre-fetched so exam tasks don't wait for it.
  sudo -u ubuntu -H trivy image --download-db-only --quiet
fi

if [[ $ROLE == worker ]]; then
  # --- strace (runtime investigation tasks) + bzip2 (gVisor tarball); Ubuntu archive packages ---
  if ! command -v strace >/dev/null || ! command -v bzip2 >/dev/null; then
    DEBIAN_FRONTEND=noninteractive apt-get install -y -qq strace bzip2 >/dev/null
  fi
  # --- falco ---
  if ! grep -q "$FALCO_VERSION" <<<"$(/usr/bin/falco --version 2>/dev/null)"; then
    fetch "https://download.falco.org/packages/bin/$UARCH/falco-$FALCO_VERSION-$UARCH.tar.gz" "$W/falco.tgz" "$(sha FALCO)"
    tar -C "$W" -xzf "$W/falco.tgz"
    src="$W/falco-$FALCO_VERSION-$UARCH"
    cp -a "$src/usr/." /usr/
    mkdir -p /etc/falco /etc/falcoctl
    # keep a user-edited falco_rules.local.yaml / falco.yaml (questions edit them); ship the defaults otherwise
    for f in falco.yaml falco_rules.yaml; do cp -a "$src/etc/falco/$f" /etc/falco/; done
    [[ -f /etc/falco/falco_rules.local.yaml ]] || cp -a "$src/etc/falco/falco_rules.local.yaml" /etc/falco/
    cp -a "$src/etc/falco/config.d" /etc/falco/ && mkdir -p /etc/falco/rules.d
    cp -a "$src/etc/falcoctl/." /etc/falcoctl/
    mkdir -p /root/lab-backup/falco && cp -a /etc/falco/falco.yaml /etc/falco/falco_rules.local.yaml /root/lab-backup/falco/
  fi
  cat >/etc/systemd/system/falco.service <<'EOF'
[Unit]
Description=Falco runtime security (k8s-exam-lab)
After=network-online.target containerd.service

[Service]
Type=simple
ExecStart=/usr/bin/falco -c /etc/falco/falco.yaml
Restart=on-failure
RestartSec=5
# keep Falco from starving a 2 GB worker
MemoryMax=400M
CPUQuota=50%

[Install]
WantedBy=multi-user.target
EOF
  systemctl daemon-reload
  # OFF by default: Falco hooks every syscall (CPU) and holds ~90 MB per worker. The Falco questions start it.
  systemctl disable --now falco >/dev/null 2>&1 || true

  # --- gVisor ---
  # runsc needs its sidecars (gvisor_sentry, ...) in gvisor-bin/ next to it
  if ! grep -q "$GVISOR_RELEASE" <<<"$(/usr/local/bin/runsc --version 2>/dev/null)" || [[ ! -x /usr/local/bin/gvisor-bin/gvisor_sentry ]]; then
    fetch "https://storage.googleapis.com/gvisor/releases/release/$GVISOR_RELEASE/$UARCH/gvisor.tar.bz2" "$W/gvisor.tbz" "$(sha GVISOR)"
    tar -C "$W" -xjf "$W/gvisor.tbz"
    install -m 0755 "$W/runsc" "$W/containerd-shim-runsc-v1" /usr/local/bin/
    rm -rf /usr/local/bin/gvisor-bin && cp -a "$W/gvisor-bin" /usr/local/bin/gvisor-bin && chmod -R a+rX /usr/local/bin/gvisor-bin
  fi
  cfg=/etc/containerd/config.toml
  if ! grep -q "containerd.runtimes.runsc\]" "$cfg"; then
    printf "\n[plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.runsc]\n  runtime_type = 'io.containerd.runsc.v1'\n" >>"$cfg"
    systemctl restart containerd
  fi
fi
echo "cks tools ready on $(hostname) ($ROLE)"
