# shellcheck shell=bash
param NODE pick lab-main-w1 lab-main-w2
param TOOL pick wget nc nslookup
param RULE pick "Network tool in container" "Recon tool launched" "Suspicious network utility"
param PREFIX pick ALERT-NETTOOL SEC-RECON LAB-NETUTIL
param NSW word
derive NS "falco-$NSW"
