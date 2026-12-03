Use context: `kubectl config use-context lab-main`

Collect information about the extension interfaces of node `{{NODE}}` and the cluster.
Write it to `{{OUT}}` on `lab-main-cp`, in exactly this format (one `KEY=value` per line, no spaces):

```
CRI_ENDPOINT=<container runtime endpoint the kubelet on {{NODE}} uses, e.g. unix:///...>
RUNTIME_VERSION=<container runtime name and version as shown by Kubernetes for {{NODE}}, e.g. containerd://1.2.3>
CNI_CONFIG=<file name (no directory) of the CNI configuration file used on {{NODE}}>
DEFAULT_PROVISIONER=<provisioner of the cluster's default StorageClass>
```
