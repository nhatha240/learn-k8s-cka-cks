Use context: `kubectl config use-context lab-main`

The Pod of Deployment `{{APP}}` in namespace `{{NS}}` stays `Pending`.

Find out why the scheduler cannot place it, and fix the cause so that 1 replica is Running.
Constraints: keep a memory request of exactly `{{MEM}}`, keep 1 replica, and do not add `nodeName`.
