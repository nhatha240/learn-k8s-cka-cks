# shellcheck shell=bash
param VALW hex 10
derive VAL "before-$VALW"
param DIRW hex 4
derive DATADIR "/var/lib/etcd-restore-$DIRW"
derive SNAP /opt/etcd-backups/lab-upgrade.db
