Use context: `kubectl config use-context lab-main`

A Deployment `{{APP}}` was created in namespace `{{NS}}`, but `kubectl -n {{NS}} get rs,pods` shows no ReplicaSet and no Pods.

Find the broken control-plane component on `lab-main-cp` and fix it, so that the Deployment gets its 2 replicas.
Do not create ReplicaSets or Pods by hand. Use `ssh lab-main-cp`.
