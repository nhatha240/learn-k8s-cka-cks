#!/usr/bin/env bash
# Runs INSIDE every lab node as root: trims RAM/CPU waste so a whole exam fits on a 16 GB host. Idempotent.
#   - background services a throwaway lab VM never needs (auto-upgrades, snapd, multipath)
#   - workers: pre-pull every image the questions use, so an exam setup does not download them all at once
# Usage: tune.sh <versions.env> <cp|worker>
set -euo pipefail
[[ $(hostname) == lab-* ]] || { echo "refusing: not a lab VM" >&2; exit 1; }
# shellcheck source=../../versions.env
. "${1:?versions.env path}"
ROLE=${2:?role cp|worker}

# unattended-upgrades alone holds ~150 MB and can grab the apt lock / CPU in the middle of an exam.
# mask (not just disable): apt-daily-upgrade.service starts unattended-upgrade even with its unit disabled.
for u in unattended-upgrades.service apt-daily.service apt-daily.timer apt-daily-upgrade.service apt-daily-upgrade.timer \
         motd-news.service motd-news.timer snapd.service snapd.socket snapd.seeded.service multipathd.service multipathd.socket; do
  [[ -n $(systemctl list-unit-files "$u" --no-legend 2>/dev/null) ]] || continue
  [[ $(systemctl is-enabled "$u" 2>/dev/null) == masked ]] && continue
  systemctl stop "$u" >/dev/null 2>&1 || true
  systemctl mask "$u" >/dev/null 2>&1 || true
done
pkill -f /usr/bin/unattended-upgrade 2>/dev/null || true

if [[ $ROLE == worker ]]; then
  for v in $(compgen -v IMG_); do
    img=${!v}
    crictl inspecti -q "$img" >/dev/null 2>&1 || crictl pull "$img" >/dev/null 2>&1 || echo "warning: could not pre-pull $img" >&2
  done
fi
echo "tuned $(hostname) ($ROLE): $(free -m | awk '/Mem/{print $7}') MB available"
