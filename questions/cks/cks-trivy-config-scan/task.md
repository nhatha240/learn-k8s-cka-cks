Use context: `kubectl config use-context lab-main`

The manifest `{{DIR}}/deploy.yaml` on `lab-main-cp` defines Deployment `{{APP}}` for namespace `{{NS}}`.

1. Scan the directory with `trivy config {{DIR}}`.
2. Fix the manifest until trivy reports **no** misconfigurations of severity **{{SEVS}}**
   (`trivy config --severity {{SEVS}} {{DIR}}` shows 0 failures). Keep the name, image, command and resource settings.
3. Apply it with `kubectl apply -f {{DIR}}/deploy.yaml`. The Deployment must become ready.
