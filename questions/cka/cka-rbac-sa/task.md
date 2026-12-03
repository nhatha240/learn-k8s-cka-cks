Use context: `kubectl config use-context lab-main`

A CI system needs least-privilege access in namespace `{{NS}}`.

1. Create the ServiceAccount `{{SA}}` in namespace `{{NS}}`.
2. Create a Role `{{ROLE}}` in `{{NS}}` that allows **only** the verbs `{{VERBS_CSV}}` on `{{RES}}`.
3. Bind the Role to the ServiceAccount with a RoleBinding named `{{RB}}`.

The ServiceAccount must not get any other permission, and none outside `{{NS}}`.
