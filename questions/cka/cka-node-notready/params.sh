# shellcheck shell=bash
param NODE pick lab-main-w1 lab-main-w2
param FAULT pick containerd-stopped runtime-endpoint kubelet-server-port
derive BACKUP /root/lab-backup/cka-node-notready
