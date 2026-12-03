Use context: `kubectl config use-context lab-upgrade`

After a configuration change on the control plane of cluster `lab-upgrade`, `kubectl` cannot reach the API server any more.

Fix the API server on `lab-upg-cp`, so that `kubectl --context lab-upgrade get nodes` works again and all kube-system Pods are healthy.
Use `ssh lab-upg-cp`, then `sudo -i`. Do not reset or re-initialize the cluster.
