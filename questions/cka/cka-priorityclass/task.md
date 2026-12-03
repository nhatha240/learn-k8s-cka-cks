Use context: `kubectl config use-context lab-main`

Namespace `{{NS}}` already has a user-defined PriorityClass `batch-low` and Deployment `{{APP}}`.

<!-- MODE=below-system -->
1. Create a PriorityClass `{{PC}}` whose value is exactly **one less** than the highest **user-defined** PriorityClass that already exists in the cluster (ignore the built-in `system-*` classes).
<!-- /MODE -->
<!-- MODE=above-existing -->
1. Create a PriorityClass `{{PC}}` whose value is exactly **1000 more** than the highest **user-defined** PriorityClass that already exists in the cluster (ignore the built-in `system-*` classes).
<!-- /MODE -->
   It must not be the default class, and it must use the preemption policy `PreemptLowerPriority`.
2. Make the Pods of Deployment `{{APP}}` use `{{PC}}`.
