# shellcheck shell=bash
param NSW word
derive NS "batch-$NSW"
param APP pick reports exporter crawler resizer
param FAULT pick image kubeconfig command config-flag
derive MANIFEST /etc/kubernetes/manifests/kube-scheduler.yaml
derive BACKUP /root/lab-backup/cka-broken-static-pod
