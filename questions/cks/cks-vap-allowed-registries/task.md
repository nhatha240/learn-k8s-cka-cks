Use context: `kubectl config use-context lab-main`

Only images from the internal registry prefix `{{ALLOWED}}` may run in production namespaces.
Enforce this with **built-in admission control** (no webhook):

1. Create a `ValidatingAdmissionPolicy` named `{{POL}}` that rejects the creation or update of a **Pod** if **any** of its
   `containers` **or** `initContainers` uses an image that does not start with `{{ALLOWED}}`.
2. Create a `ValidatingAdmissionPolicyBinding` named `{{POL}}` with `validationActions: [Deny]`, applying **only** to
   namespaces that have the label `{{LABEL}}`.
3. Add that label to namespace `{{NS}}`.

Pods in other namespaces must not be affected.
