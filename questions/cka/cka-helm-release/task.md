Use context: `kubectl config use-context lab-main`

The Helm chart `webapp` is available as packaged files in `{{CHARTDIR}}` on `lab-main-cp` (`webapp-1.0.0.tgz` and `webapp-2.0.0.tgz`).

<!-- MODE=install -->
Install release `{{REL}}` in namespace `{{NS}}` from chart **version 1.0.0**, with `replicaCount={{REPLICAS}}` and `service.type=NodePort`.
<!-- /MODE -->
<!-- MODE=upgrade -->
Release `{{REL}}` in namespace `{{NS}}` runs chart version 1.0.0. Upgrade it to chart **version 2.0.0** and set `replicaCount={{REPLICAS}}`.
Keep all other values that are already set on the release (`service.type=NodePort`).
<!-- /MODE -->
<!-- MODE=rollback -->
Release `{{REL}}` in namespace `{{NS}}` was just upgraded, and the new revision is broken (its Pods do not start).
Roll the release back to the **last working revision**. Do not uninstall the release.
<!-- /MODE -->
