Use context: `kubectl config use-context lab-upgrade`

A snapshot of the `lab-upgrade` etcd was saved to `{{SNAP}}` on `lab-upg-cp`. Since then, someone deleted
ConfigMap `release-config` in namespace `default` and created ConfigMap `accident` there.

Restore the cluster state from the snapshot:
- restore into the new data directory `{{DATADIR}}`
- make the etcd static Pod on `lab-upg-cp` use that directory

Afterwards `release-config` must exist again (data `version={{VAL}}`), `accident` must be gone, and the API server must work.
Use `ssh lab-upg-cp`, then `sudo -i`.
