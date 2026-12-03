# shellcheck shell=bash
param NODE pick lab-main-w1 lab-main-w2
param FAULT pick disabled config-path ca-path binary-path
derive DROPIN /usr/lib/systemd/system/kubelet.service.d/10-kubeadm.conf
derive BACKUP "/root/lab-backup/cka-broken-kubelet"
