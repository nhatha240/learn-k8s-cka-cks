Use context: `kubectl config use-context lab-main`

In namespace `{{NS}}`, Service `{{APP}}` (port `{{PORT}}`) should send traffic to the Pods of Deployment `{{APP}}`,
but clients get connection errors.

Fix the **Service** so that `http://{{APP}}.{{NS}}:{{PORT}}` reaches the application. Do not modify the Deployment.
