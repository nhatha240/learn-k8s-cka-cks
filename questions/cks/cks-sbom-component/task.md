Use context: `kubectl config use-context lab-main`

Namespace `{{NS}}` runs the Deployments `frontend`, `fetcher` and `legacy`, each with a different image.
Use `trivy` on `lab-main-cp`.

1. Generate a Software Bill of Materials (SBOM) in **{{FORMAT}}** format for the image of Deployment `{{TARGET}}`
   and save it as `{{SBOM}}`.
2. A security advisory affects the OS package **`{{PKG}}`**. Find the **one** Deployment whose image contains this package.
   Write its name into `{{OUT}}`, then **delete** that Deployment. Keep the other two.
