# shellcheck shell=bash
param NSW word
derive NS "tools-$NSW"
param BADSA sample 2 backup-agent log-shipper metrics-scraper cert-renewer
param OKSA pick dashboard-reader inventory-bot
param MODE pick one two
derive OUT /opt/answers/cks-rbac-cluster-admin-binding/admins.txt
