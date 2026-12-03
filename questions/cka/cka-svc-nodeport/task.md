Use context: `kubectl config use-context lab-main`

Deployment `{{APP}}` in namespace `{{NS}}` listens on container port `5678` (the port is named `web`).

Expose it with a Service named `{{SVC}}`:
- type `NodePort`
- Service port `{{PORT}}`, targeting the container port by its **name**
- node port exactly `{{NODEPORT}}`

The application must answer on `http://<any-node-IP>:{{NODEPORT}}`.
