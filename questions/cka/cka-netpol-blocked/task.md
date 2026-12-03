Use context: `kubectl config use-context lab-main`

In namespace `{{NS}}`, Pods with `app={{WEB}}` can no longer connect to Service `{{DB}}` (port `{{PORT}}`).
The namespace has a default-deny NetworkPolicy that must stay in place.

Create an additional NetworkPolicy named `{{NP}}` so that `app={{WEB}}` Pods can reach the `app={{DB}}` Pods on port `{{PORT}}`.
All other traffic must stay blocked. Do not edit or delete the existing policies.
