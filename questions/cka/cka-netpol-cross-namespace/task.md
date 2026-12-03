Use context: `kubectl config use-context lab-main`

The database Pods (`app=db`) in namespace `{{NSDB}}` listen on TCP port `{{PORT}}` (Service `db`).

Create a NetworkPolicy `{{NP}}` in `{{NSDB}}` so that the `app=db` Pods accept connections **only** from:
- Pods labelled `role=api` that run in namespaces labelled `team={{TEAM}}` (namespace `{{NSAPP}}` has this label), on port `{{PORT}}`.

Pods with `role=api` in other namespaces (for example `{{NSOTHER}}`), and other Pods in `{{NSAPP}}`, must be blocked.
