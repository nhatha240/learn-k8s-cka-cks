Use context: `kubectl config use-context lab-main`

Namespace `{{NS}}` holds several Secrets. ServiceAccount `{{SA}}` must be able to read **exactly one** of them: `{{SECRET}}`.

Create a Role `{{ROLE}}` and a RoleBinding `{{ROLE}}` in `{{NS}}` so that `{{SA}}` can `get` the Secret `{{SECRET}}`, and nothing else:
it must **not** be able to `get` any other Secret, and must **not** be able to `list` or `watch` Secrets.
