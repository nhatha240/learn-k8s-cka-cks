Use context: `kubectl config use-context lab-main`

Namespace `{{NS}}` runs five Deployments: `web`, `proxy`, `cache`, `toolbox` and `fetcher`.

Use `trivy` (installed on `lab-main-cp`) to scan the image of every Deployment.
**Delete** every Deployment whose image has at least one vulnerability of severity **{{SEV}}**. Keep the others.

Tip: `trivy image --severity {{SEV}} <image>`. Scanning the first image takes a minute; later scans use the cache.
