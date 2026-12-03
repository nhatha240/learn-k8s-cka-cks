Use context: `kubectl config use-context lab-upgrade`

Cluster `lab-upgrade` runs Kubernetes `v{{FROM}}`. Upgrade it to exactly `v{{TO}}`:

1. Upgrade the control plane node `lab-upg-cp`: kubeadm, the control-plane components, kubelet and kubectl.
2. Then upgrade the worker node `lab-upg-w1`: kubeadm, kubelet and kubectl.

Drain each node before you upgrade its kubelet, and make it schedulable again afterwards.
Keep the packages on hold after the upgrade. Use `ssh lab-upg-cp` / `ssh lab-upg-w1`, then `sudo -i`.
The package repository for `v{{TO_MINOR}}` is `https://pkgs.k8s.io/core:/stable:/v{{TO_MINOR}}/deb/`.
