Use context: `kubectl config use-context lab-main`

ServiceAccount `{{SA}}` in namespace `{{NS}}` is used by a CI pipeline. It has far more permissions than it needs,
through the binding `{{OLD}}`.

Reduce it to **least privilege**. The ServiceAccount may only:
- `get`, `list` and `watch` **{{RES}}** in `{{NS}}`
- `get`, `create`, `update` and `patch` **deployments** (API group `apps`) in `{{NS}}`

Create a Role `{{ROLE}}` and a RoleBinding `{{ROLE}}` in `{{NS}}` for this, and delete the binding `{{OLD}}`.
The ServiceAccount must have no other permissions, in this namespace or any other.
