Use context: `kubectl config use-context lab-main`

Namespace `{{NS}}` runs Deployment `{{APP}}` behind Service `{{APP}}` (port `80`).
A certificate and key for `{{HOST}}` are in `{{CERTDIR}}/tls.crt` and `{{CERTDIR}}/tls.key` on `lab-main-cp`.

1. Create a TLS Secret `{{SECRET}}` in `{{NS}}` from these files.
2. Create a Gateway `{{GW}}` in `{{NS}}` with `gatewayClassName: cilium`. It must have **only one** listener: HTTPS on port `443` for hostname `{{HOST}}`, terminating TLS with `{{SECRET}}`. There must be **no** plain HTTP listener.
3. Create an HTTPRoute `{{ROUTE}}` that sends every request for `{{HOST}}` on `{{GW}}` to Service `{{APP}}` port `80`.

Test it from `lab-main-cp` (the Gateway gets a Service named `cilium-gateway-{{GW}}`):
`curl --cacert {{CERTDIR}}/tls.crt --resolve {{HOST}}:443:<ClusterIP> https://{{HOST}}/`
