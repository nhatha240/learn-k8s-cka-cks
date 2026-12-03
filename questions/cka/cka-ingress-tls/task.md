Use context: `kubectl config use-context lab-main`

A certificate and key for `{{HOST}}` are in `{{CERTDIR}}/{{HOSTW}}.crt` and `{{CERTDIR}}/{{HOSTW}}.key` on `lab-main-cp`.
Service `{{APP}}` (port 80) runs in namespace `{{NS}}`.

1. Store the certificate and key as a TLS Secret named `{{SECRET}}` in `{{NS}}`.
2. Create an Ingress `{{APP}}` (class `cilium`) that serves `https://{{HOST}}/` with this certificate and routes all paths to Service `{{APP}}`.
