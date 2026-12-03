# shellcheck shell=bash
param NSW word
derive NS "sts-$NSW"
param STS pick web kv-store ledger
param SVC pick web-headless kv peers
param SIZE pick 256Mi 512Mi 1Gi
param MOUNT pick /usr/share/nginx/html /data /var/lib/app
