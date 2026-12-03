# shellcheck shell=bash
param FAULT pick alwaysallow noderestriction both
derive MANIFEST /etc/kubernetes/manifests/kube-apiserver.yaml
derive BACKUP /root/lab-backup/cks-apiserver-hardening
