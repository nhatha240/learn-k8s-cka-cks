# shellcheck shell=bash
param NSW word
derive NS "dns-$NSW"
param SVC pick backend users quotes weather
param PORT int 8200 8299
param FAULT pick scaled-zero corefile-zone svc-selector corefile-forward
derive BACKUP "$HOME/.lab-backup/cka-coredns-broken"
