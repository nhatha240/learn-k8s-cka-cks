Use context: `kubectl config use-context lab-main`

Create a HorizontalPodAutoscaler named `{{APP}}` (API `autoscaling/v2`) in namespace `{{NS}}` for Deployment `{{APP}}`:
- between `{{MIN}}` and `{{MAX}}` replicas
- target average **CPU utilization** of `{{CPU}}%`
- when scaling down, use a stabilization window of `{{STAB}}` seconds

The HPA must be able to read metrics: its current CPU value must not stay `<unknown>`.
