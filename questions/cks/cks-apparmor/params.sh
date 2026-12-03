# shellcheck shell=bash
param NODE pick lab-main-w1 lab-main-w2
param MODE pick write network
param PW pick sentinel warden guard shield
derive PROFILE "k8s-$PW-$MODE"
param NSW word
derive NS "hardened-$NSW"
param POD pick audit-agent ledger-sync cache-warmer
derive SRC "/root/apparmor/$PROFILE"
