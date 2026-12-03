Use context: `kubectl config use-context lab-main`

Deployment `{{APP}}` in namespace `{{NS}}` references its image by **tag**. A tag can be moved to a different image at any time.

Pin the image of `{{APP}}` to the **digest** of the image that its pods are running right now
(format `<repository>@sha256:<digest>`). The Deployment must stay healthy.
