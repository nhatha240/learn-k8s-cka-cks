# shellcheck shell=bash
param FAULT pick etcd-port tls-cert admission-plugin service-cidr
derive MANIFEST /etc/kubernetes/manifests/kube-apiserver.yaml
derive BACKUP /root/lab-backup/cka-broken-apiserver
