Use context: `kubectl config use-context lab-main`

Deployment `{{APP}}` in namespace `{{NS}}` is not healthy: its Pods are crashing, restarting or never start.

Fix the Deployment so that all replicas are Running and Ready and stop restarting. Keep these constraints:
- the image stays the same
- the container still gets the environment variable `APP_MODE` from ConfigMap `{{CM}}` (key `mode`)
- the container keeps an HTTP liveness probe
