# shellcheck shell=bash
param NODE pick lab-main-w1 lab-main-w2
param SVC pick legacy-ftpd vendor-telemetry debug-shelld old-backupd
param PORT int 20000 29999
derive BIN "/usr/local/sbin/$SVC"
derive OUT /opt/answers/cks-reduce-attack-surface/service.txt
