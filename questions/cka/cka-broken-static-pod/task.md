Use context: `kubectl config use-context lab-main`

New Pods of Deployment `{{APP}}` in namespace `{{NS}}` stay `Pending`. Pods that already ran are fine.

Find the broken control-plane component on `lab-main-cp` and fix it. Do not create Pods with `nodeName` to work around it.
SSH to the node with `ssh lab-main-cp`.
