Use context: `kubectl config use-context lab-main`

A Kustomize base for application `{{APP}}` is in `{{BASEDIR}}/base` on `lab-main-cp`.

Create an overlay in `{{BASEDIR}}/overlays/prod` that uses this base and:
- puts every resource into namespace `{{NS}}` (create the namespace)
- adds the name prefix `prod-`
- sets the Deployment to `{{REPLICAS}}` replicas
- adds the label `env={{ENVL}}` to all resources
- generates a ConfigMap `app-config` with the literal `LOG_LEVEL={{LEVEL}}`. The Deployment already consumes `app-config` through `envFrom`.

Apply the overlay with `kubectl apply -k`.
