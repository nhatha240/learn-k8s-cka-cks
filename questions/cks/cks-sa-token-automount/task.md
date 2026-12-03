Use context: `kubectl config use-context lab-main`

Deployment `{{APP}}` in namespace `{{NS}}` runs with ServiceAccount `{{SA}}`. The application never talks to the Kubernetes API,
yet every pod gets an API token mounted at `/var/run/secrets/kubernetes.io/serviceaccount/`.

<!-- MODE=serviceaccount -->
Make sure **no** pod that uses ServiceAccount `{{SA}}` gets a token mounted automatically. Configure this on the **ServiceAccount**.
Also stop the `default` ServiceAccount of `{{NS}}` from auto-mounting tokens.
<!-- /MODE -->
<!-- MODE=pod -->
ServiceAccount `{{SA}}` is also used by Deployment `{{OTHER}}`, which **does** need its token. Do **not** change the ServiceAccount.
Make sure the pods of `{{APP}}` no longer get a token mounted, by changing the **Deployment** `{{APP}}` only.
<!-- /MODE -->

The running pods of `{{APP}}` must not have a token after your change.
