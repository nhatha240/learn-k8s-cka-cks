Use context: `kubectl config use-context lab-main`

Node `{{NODE}}` needs a kernel update. Prepare it for maintenance:

1. Evict all workloads from `{{NODE}}` (DaemonSet Pods may stay), and make sure no new Pods are scheduled there.
   The unmanaged Pod `{{BARE}}` in namespace `{{NS}}` may be deleted. Some Pods use `emptyDir` volumes.
2. The maintenance is simulated: once `{{NODE}}` is empty, make it schedulable again.

At the end, Deployment `{{APP}}` in `{{NS}}` must have all its replicas Ready, and none of them may run on `{{NODE}}`.
