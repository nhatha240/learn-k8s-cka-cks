Use context: `kubectl config use-context lab-main`

In namespace `{{NS}}`, Deployments must not use floating image references.

Create a `ValidatingAdmissionPolicy` `{{POL}}` and a `ValidatingAdmissionPolicyBinding` `{{POL}}` (action `Deny`, scoped to namespace `{{NS}}` only)
that reject the creation or update of a **Deployment** when **any** of its containers:
<!-- MODE=tag -->
- uses the tag `:latest`, **or**
- has **no tag at all** (for example `nginx` or `ghcr.io/acme/api`). An image pinned by digest (`...@sha256:...`) is fine.
<!-- /MODE -->
<!-- MODE=digest -->
- is **not** pinned by digest (the image must contain `@sha256:`).
<!-- /MODE -->

The rejection message must be: `{{MSG}}`
