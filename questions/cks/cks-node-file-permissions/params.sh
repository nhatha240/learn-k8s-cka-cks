# shellcheck shell=bash
param NODE pick lab-main-w1 lab-main-w2
param BAD sample 2 /var/lib/kubelet/config.yaml /etc/kubernetes/kubelet.conf /etc/kubernetes/pki/ca.crt
derive FILES "/var/lib/kubelet/config.yaml /etc/kubernetes/kubelet.conf /etc/kubernetes/pki/ca.crt"
derive BACKUP /root/lab-backup/cks-node-file-permissions
