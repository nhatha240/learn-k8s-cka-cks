Use context: `kubectl config use-context lab-main`

Deployment `{{APP}}` in namespace `{{NS}}` has a rollout history with several revisions. The latest revision is broken.

1. Roll the Deployment back to **revision {{REV}}**. Find out which image that revision used.
2. Change its rolling update strategy to `maxSurge={{SURGE}}` and `maxUnavailable={{UNAVAIL}}`.
3. Write the image of revision {{REV}} into `/opt/answers/cka-rollout-rollback/image.txt` on `lab-main-cp`.

All replicas must be Ready at the end.
