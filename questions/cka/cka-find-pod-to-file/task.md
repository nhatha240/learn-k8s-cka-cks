Use context: `kubectl config use-context lab-main`

Namespace `{{NS}}` runs several Pods (`worker-1` to `worker-5`).

<!-- MODE=restarts -->
Find the Pod with the **most container restarts**, and write only its name into `{{OUT}}` on `lab-main-cp`.
<!-- /MODE -->
<!-- MODE=logline -->
Exactly one Pod logs the line `{{ERR}}`. Find it, and write only its name into `{{OUT}}` on `lab-main-cp`.
<!-- /MODE -->
<!-- MODE=label -->
Write the names of all Pods that have the label `team={{TEAM}}` into `{{OUT}}` on `lab-main-cp`, one per line, sorted alphabetically.
<!-- /MODE -->
