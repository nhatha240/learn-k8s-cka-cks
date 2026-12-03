# shellcheck shell=bash
param MODE pick aescbc secretbox
param KEYNAME pick key1 primary k8s-2026 main
param NSW word
derive NS "vault-$NSW"
param SEC pick stripe-key ldap-bind-password signing-secret
derive ENCDIR /etc/kubernetes/enc
derive ENC /etc/kubernetes/enc/enc.yaml
derive MANIFEST /etc/kubernetes/manifests/kube-apiserver.yaml
derive BACKUP /root/lab-backup/cks-secrets-encryption
