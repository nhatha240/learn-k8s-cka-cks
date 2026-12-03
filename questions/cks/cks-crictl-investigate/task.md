Use context: `kubectl config use-context lab-main`

One container on the worker nodes runs a process whose command line contains `{{PROC}}` (a known crypto-miner name).

1. Find it with the container runtime tools on the nodes (`ssh lab-main-w1` / `ssh lab-main-w2`, then `sudo crictl ...` and `ps`).
2. Write the pod as `<namespace>/<pod-name>` into `{{OUT}}` on `lab-main-cp`.
3. Delete that pod. Do not delete any other pod.
