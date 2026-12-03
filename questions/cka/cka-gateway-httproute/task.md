Use context: `kubectl config use-context lab-main`

Namespace `{{NS}}` has a Gateway `{{GW}}` (class `cilium`, HTTP listener on port 80) and two Services:
`app-stable` and `app-canary`, both on port `{{PORT}}`.

Create an HTTPRoute named `{{ROUTE}}` in `{{NS}}`, attached to Gateway `{{GW}}`, for hostname `{{HOST}}`:
1. Requests whose header `{{HDR}}` equals `{{HVAL}}` go to `app-canary`, whatever the path.
2. All other requests with path prefix `{{PFX}}` go to `app-stable`.
3. Nothing else is routed.
