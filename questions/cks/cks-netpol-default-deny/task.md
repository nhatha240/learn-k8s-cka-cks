Use context: `kubectl config use-context lab-main`

Namespace `{{NS}}` runs Deployment `{{API}}` (Service `{{API}}`, TCP port `{{PORT}}`) and Deployment `{{FRONT}}` (pods labelled `app={{FRONT}}`).
Right now every pod can talk to every other pod, and to anything in the cluster.

1. Create a NetworkPolicy named `{{DENY}}` in `{{NS}}` that **denies all ingress and all egress** traffic for **every** pod in the namespace.
2. Create a second NetworkPolicy named `{{ALLOW}}` that allows **only** pods with `app={{FRONT}}` to connect to pods with `app={{API}}` on TCP port `{{PORT}}`.
3. All pods in `{{NS}}` must still be able to resolve DNS (UDP and TCP port `53` to namespace `kube-system`). You may put this rule in either policy.

Nothing else may be allowed: no other pod may reach `{{API}}`, and pods in `{{NS}}` must not reach other namespaces such as `{{NS2}}`.
