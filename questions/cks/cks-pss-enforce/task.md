Use context: `kubectl config use-context lab-main`

1. Make the Pod Security admission controller **enforce** the `{{LEVEL}}` Pod Security Standard (version `latest`) in namespace `{{NS}}`.
2. Deployment `{{APP}}` in `{{NS}}` violates this standard. Change the Deployment so that it complies and its pods run again.
   The application must keep working (it serves HTTP on port `5678`).

When you are done, **no running pod** in `{{NS}}` may violate the `{{LEVEL}}` standard.
