Use context: `kubectl config use-context lab-upgrade`

Cluster `lab-upgrade` uses Calico as its CNI. New Pods scheduled on node `{{NODE}}` stay in `ContainerCreating`,
or the Calico agent on that node is not healthy.

1. Find the cause and fix the CNI on `{{NODE}}`.
2. Create Pod `{{POD}}` in namespace `default` (image `busybox`, command `sleep 3600`), scheduled on `{{NODE}}`. It must be Running with a Pod IP.

Do not uninstall Calico and do not reset the node. Use `ssh {{NODE}}`.
