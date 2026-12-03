Use context: `kubectl config use-context lab-main`

Create a snapshot of the etcd instance that runs on `lab-main-cp` (`https://127.0.0.1:2379`) and save it to `{{SNAP}}` on `lab-main-cp`.

Use the certificates in `/etc/kubernetes/pki/etcd/`. The snapshot must contain the current cluster state,
including ConfigMap `backup-marker` in namespace `{{CMNS}}`. Do not stop etcd.
