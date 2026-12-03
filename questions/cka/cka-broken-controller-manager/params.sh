# shellcheck shell=bash
param NSW word
derive NS "deploy-$NSW"
param APP pick notifier scheduler-ui webhooks feeds
param FAULT pick kubeconfig signing-cert command image
derive MANIFEST /etc/kubernetes/manifests/kube-controller-manager.yaml
derive BACKUP /root/lab-backup/cka-broken-controller-manager
