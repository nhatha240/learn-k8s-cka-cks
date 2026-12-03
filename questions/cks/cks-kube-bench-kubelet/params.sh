# shellcheck shell=bash
param NODE pick lab-main-w1 lab-main-w2
param FAULT pick anonymous alwaysallow readonly
param NSW word
derive NS "bench-$NSW"
derive CFG /var/lib/kubelet/config.yaml
derive BACKUP /root/lab-backup/cks-kube-bench-kubelet
