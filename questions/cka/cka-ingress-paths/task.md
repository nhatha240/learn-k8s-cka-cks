Use context: `kubectl config use-context lab-main`

Namespace `{{NS}}` has two Services: `{{S1}}` (port `{{PORT1}}`) and `{{S2}}` (port `{{PORT2}}`).

Create an Ingress named `{{ING}}` in namespace `{{NS}}` with IngressClass `cilium` that routes host `{{HOST}}`:
- path `{{P1}}` (Prefix) to Service `{{S1}}`
- path `{{P2}}` (Prefix) to Service `{{S2}}`

Any other path on this host must not reach either Service.
