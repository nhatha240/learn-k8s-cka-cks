# shellcheck shell=bash
param MODE pick scheduler controller-manager both
derive MANI /etc/kubernetes/manifests
derive BACKUP /root/lab-backup/cks-kube-bench-control-plane
