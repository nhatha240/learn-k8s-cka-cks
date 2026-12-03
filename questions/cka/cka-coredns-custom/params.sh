# shellcheck shell=bash
param MODE pick hosts rewrite
param NSW word
derive NS "dns-$NSW"
param HN pick legacy-db mainframe ldap-old
param IPL int 10 250
derive HOSTIP "10.200.0.$IPL"
derive HOSTNAME_FQ "$HN.corp.internal"
param ALIAS pick billing.company.lab orders.company.lab catalog.company.lab
derive BACKUP "$HOME/.lab-backup/cka-coredns-custom"
