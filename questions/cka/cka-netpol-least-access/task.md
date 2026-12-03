Use context: `kubectl config use-context lab-main`

Namespace `{{NS}}` runs these workloads:
- pods labelled `app={{CLIENT}}`
- pods labelled `app={{API}}`, exposed by Service `{{API}}` on TCP port `{{PORT}}`
- pods labelled `app={{DECOY}}`, exposed by Service `{{DECOY}}` on TCP port `9100`

Create a NetworkPolicy named `{{NP}}` in `{{NS}}`:

<!-- MODE=ingress -->
- Pods with `app={{API}}` must accept incoming traffic **only** from pods with `app={{CLIENT}}` in the same namespace, and **only** on TCP port `{{PORT}}`.
- Do not affect any other pod.
<!-- /MODE -->
<!-- MODE=egress -->
- Pods with `app={{CLIENT}}` may send traffic **only** to pods with `app={{API}}` on TCP port `{{PORT}}`.
- They must still be able to resolve DNS: UDP and TCP 53 to the `kube-system` namespace.
- Do not affect any other pod.
<!-- /MODE -->
