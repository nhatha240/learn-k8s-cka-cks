Use context: `kubectl config use-context lab-main`

`kube-bench run --targets node` on node `{{NODE}}` reports failed checks in section **4.1 (Worker Node Configuration Files)**.

Fix them. These files on `{{NODE}}` must have permissions `600` or stricter, and must be owned by `root:root`:

- `/var/lib/kubelet/config.yaml`
- `/etc/kubernetes/kubelet.conf`
- `/etc/kubernetes/pki/ca.crt`

The kubelet must keep running and `{{NODE}}` must stay `Ready`.
