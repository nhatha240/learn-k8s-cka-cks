Use context: `kubectl config use-context lab-main`

The platform team runs Gateway `shared` in namespace `{{NSGW}}`. Its listener only accepts routes from namespaces
labelled `{{LKEY}}=granted`. Service `api` (port `{{PORT}}`) runs in namespace `{{NSBACK}}`.

Your team owns namespace `{{NSAPP}}`. Make `http://{{HOST}}/` reach Service `api` through Gateway `shared`:
1. Create an HTTPRoute `{{ROUTE}}` in **`{{NSAPP}}`**, attached to Gateway `shared`, for hostname `{{HOST}}`, sending all paths to `api` in `{{NSBACK}}`.
2. Make whatever changes are needed so that the Gateway accepts the route **and** the route may reference the Service in another namespace.

Do not modify the Gateway, and do not move the Service.
