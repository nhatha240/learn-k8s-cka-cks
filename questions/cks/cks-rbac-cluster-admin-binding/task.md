Use context: `kubectl config use-context lab-main`

An audit found that some ServiceAccounts in namespace `{{NS}}` are **cluster-admin** through ClusterRoleBindings.

1. Find every ServiceAccount in `{{NS}}` that is bound to the ClusterRole `cluster-admin` by a ClusterRoleBinding.
   Write them into `{{OUT}}` on `lab-main-cp`, one per line as `<namespace>:<name>`, sorted alphabetically.
2. Delete **only** those ClusterRoleBindings. Other ClusterRoleBindings for ServiceAccounts in `{{NS}}` must stay.
