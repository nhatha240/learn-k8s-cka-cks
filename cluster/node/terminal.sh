#!/usr/bin/env bash
# Runs INSIDE lab-main-cp as root: installs the pinned ttyd and runs it as user ubuntu (the exam terminal).
# Idempotent; `lab web` calls it every time because 'lab restore' rolls the VM back to the clean snapshot.
set -euo pipefail
[[ $(hostname) == lab-*-cp ]] || { echo "refusing: not a lab control-plane VM" >&2; exit 1; }
# Usage: terminal.sh <versions.env> <path-token>  (lab web copies it to /tmp so it never touches /opt/lab mid-session)
# The terminal is served only under /<path-token>/: ttyd has no auth of its own, and the secret path keeps
# DNS-rebinding pages and pods on the Multipass network from reaching the shell.
# shellcheck source=../../versions.env
. "${1:?versions.env path}"
TOKEN=${2:-}
[[ $TOKEN =~ ^[0-9a-f]{32}$ ]] || { echo "usage: terminal.sh <versions.env> <32-hex token>" >&2; exit 1; }
ARCH=$(dpkg --print-architecture)
case $ARCH in amd64) REL=x86_64 ;; arm64) REL=aarch64 ;; *) echo "unsupported arch $ARCH" >&2; exit 1 ;; esac
sha_var="TTYD_SHA256_$ARCH"

if ! grep -q "$TTYD_VERSION" <<<"$(/usr/local/bin/ttyd --version 2>/dev/null)"; then
  curl -fsSL --retry 5 --retry-delay 3 -o /tmp/ttyd "https://github.com/tsl0922/ttyd/releases/download/$TTYD_VERSION/ttyd.$REL"
  echo "${!sha_var}  /tmp/ttyd" | sha256sum -c --quiet - || { echo "checksum mismatch: ttyd" >&2; exit 1; }
  install -m 0755 /tmp/ttyd /usr/local/bin/ttyd && rm -f /tmp/ttyd
fi

# -O: only accept websocket connections whose Origin matches the ttyd host (blocks cross-site hijacking).
# -W: writable. The VM is only reachable on the host-only Multipass network.
unit=/etc/systemd/system/lab-ttyd.service
want="[Unit]
Description=k8s-exam-lab web terminal
After=network-online.target

[Service]
User=ubuntu
WorkingDirectory=/home/ubuntu
Environment=HOME=/home/ubuntu TERM=xterm-256color
ExecStart=/usr/local/bin/ttyd -p $TTYD_PORT -b /$TOKEN -W -O -t fontSize=15 -t titleFixed=lab-main-cp -t disableLeaveAlert=true bash -l
Restart=always

[Install]
WantedBy=multi-user.target"
if [[ "$(cat "$unit" 2>/dev/null)" != "$want" ]]; then
  ( umask 077; printf '%s\n' "$want" >"$unit" )
  systemctl daemon-reload
  systemctl enable lab-ttyd >/dev/null 2>&1
  systemctl restart lab-ttyd
fi
systemctl is-active --quiet lab-ttyd || systemctl restart lab-ttyd
echo "ttyd $TTYD_VERSION on :$TTYD_PORT (secret path)"
