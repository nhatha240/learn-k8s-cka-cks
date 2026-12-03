Use context: `kubectl config use-context lab-main`

Secret `{{SECRET}}` in namespace `{{NS}}` was **deleted** yesterday. An excerpt of the API server audit log is in `{{LOG}}` on `lab-main-cp`.

1. Find the user who deleted it. Write only the username into `{{OUT}}`.
2. That user gets access to `{{NS}}` through a RoleBinding. Delete **that** RoleBinding. Other RoleBindings in `{{NS}}` must stay.
