# shellcheck shell=bash
param FILEW hex 6
derive SNAP "/opt/etcd-backups/snapshot-$FILEW.db"
param MARKW hex 12
derive MARK "lab-$MARKW"
param CMNS pick kube-public default
