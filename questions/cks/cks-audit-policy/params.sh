# shellcheck shell=bash
param NSW word
derive NS "finance-$NSW"
param RES pick configmaps deployments serviceaccounts
param MAXAGE int 3 30
param MAXBACKUP int 2 9
derive POLDIR /etc/kubernetes/audit
derive POLICY /etc/kubernetes/audit/policy.yaml
derive LOGDIR /var/log/kubernetes/audit
derive LOG /var/log/kubernetes/audit/audit.log
derive MANIFEST /etc/kubernetes/manifests/kube-apiserver.yaml
derive BACKUP /root/lab-backup/cks-audit-policy
