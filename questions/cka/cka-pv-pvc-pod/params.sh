# shellcheck shell=bash
param NSW word
derive NS "data-$NSW"
param PVW word
derive PV "pv-$PVW"
derive PVC "claim-$PVW"
param POD pick writer recorder archiver collector
param SIZE pick 1Gi 2Gi 512Mi
param MODE pick ReadWriteOnce ReadWriteMany ReadOnlyMany
param SC pick manual slow-disk archive
param DIRW hex 6
derive HOSTDIR "/srv/lab-$DIRW"
param MOUNT pick /data /var/www/data /opt/store /mnt/vol
