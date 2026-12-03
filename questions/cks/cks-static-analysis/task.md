Use context: `kubectl config use-context lab-main`

A team wants to ship `{{APP}}`. Review their files in `{{DIR}}` on `lab-main-cp` and fix the security problems.

**`{{DIR}}/Dockerfile`**
- the base image must be pinned to `{{BASE}}` (no `latest`)
- no credentials may be baked into the image (remove the `{{SECRETENV}}` line, do not move it to `ARG`)
- the container must run as the non-root UID `{{RUNAS}}` (the **last** `USER` instruction)

**`{{DIR}}/deploy.yaml`**
Namespace `{{NS}}` enforces the `restricted` Pod Security Standard. Fix the manifest so that it complies, keeping the
Deployment name, the image and the command. Run the container as UID `{{RUNAS}}`.
Then apply it: `kubectl apply -f {{DIR}}/deploy.yaml`. The Deployment must become ready.
