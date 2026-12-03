Use context: `kubectl config use-context lab-main`

A private key and a certificate signing request for user `{{USERN}}` (group `{{GROUP}}`) are in `{{CERTDIR}}/{{USERN}}.key` and `{{CERTDIR}}/{{USERN}}.csr` on `lab-main-cp`.

1. Create a Kubernetes `CertificateSigningRequest` named `{{USERN}}` for this CSR, for **client authentication** against the API server, valid for 24 hours.
2. Approve it, and save the issued certificate to `{{CERTDIR}}/{{USERN}}.crt`.
3. Allow user `{{USERN}}` to `get`, `list` and `watch` `{{RES}}` in namespace `{{NS}}` only.
   Create a Role `{{USERN}}-reader` and a RoleBinding `{{USERN}}-reader`.

It must be possible to use the key and certificate to list `{{RES}}` in `{{NS}}`.
