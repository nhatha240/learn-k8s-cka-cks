Use context: `kubectl config use-context lab-main`

A CIS benchmark run reported problems with the **kubelet** on node `{{NODE}}`.
Run `kube-bench` on that node yourself (`ssh {{NODE}}`, then `sudo kube-bench run --targets node`) and fix the kubelet so that:

- anonymous requests to the kubelet API are **rejected** (`authentication.anonymous.enabled: false`)
- the kubelet authorizes requests through the API server (`authorization.mode: Webhook`), never `AlwaysAllow`
- the unauthenticated read-only port is **disabled** (`readOnlyPort: 0`)

The kubelet must keep running and `{{NODE}}` must stay `Ready`.
