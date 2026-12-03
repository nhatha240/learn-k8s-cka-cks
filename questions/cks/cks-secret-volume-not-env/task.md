Use context: `kubectl config use-context lab-main`

Deployment `{{APP}}` in namespace `{{NS}}` gets the database password from Secret `{{SECRET}}` (key `{{KEY}}`) as the environment variable `{{ENVN}}`.
Environment variables leak easily (crash dumps, `/proc/<pid>/environ`, debug endpoints, child processes).

Change the Deployment so that:
- the secret is **no longer** exposed as an environment variable
- the Secret `{{SECRET}}` is mounted as a **read-only** volume at `{{MOUNT}}`, so the password is in the file `{{MOUNT}}/{{KEY}}`

All replicas must be running.
