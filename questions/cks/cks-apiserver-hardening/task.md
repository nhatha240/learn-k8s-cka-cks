Use context: `kubectl config use-context lab-main`

Someone "debugged" the API server of `lab-main` and left it in an insecure state. Harden `kube-apiserver` on `lab-main-cp`:

- requests must be authorized **only** by the `Node` and `RBAC` authorizers (`--authorization-mode=Node,RBAC`)
- the `NodeRestriction` admission plugin must be enabled, so a kubelet can only modify its **own** Node and the Pods bound to it
- profiling must be disabled (`--profiling=false`)

The API server must be healthy afterwards. Keep all other flags.
