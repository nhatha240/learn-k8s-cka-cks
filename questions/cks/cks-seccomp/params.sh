# shellcheck shell=bash
param NODE pick lab-main-w1 lab-main-w2
param MODE pick mkdir chmod
param PW pick strict hardened locked minimal
derive PROFILE "$PW-no-$MODE.json"
derive SRC "/root/seccomp/$PROFILE"
derive DEST "/var/lib/kubelet/seccomp/profiles"
param NSW word
derive NS "sandbox-$NSW"
param POD pick uploader resizer exporter
param DEP pick api-gateway session-store
