Use context: `kubectl config use-context lab-main`

Namespace `{{NS}}` runs several Deployments. Some of them are dangerous: their pods run **privileged** containers,
or share a **host namespace** (`hostPID`, `hostIPC` or `hostNetwork`).

1. Write the names of all such Deployments into `{{OUT}}` on `lab-main-cp`, one per line, sorted alphabetically.
2. Scale each of them to `0` replicas. Leave the other Deployments running.
