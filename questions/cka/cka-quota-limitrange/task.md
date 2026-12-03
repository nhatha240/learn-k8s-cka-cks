Use context: `kubectl config use-context lab-main`

Namespace `{{NS}}` is a new tenant namespace. Configure it:

1. A ResourceQuota `tenant-quota` that limits the namespace to at most `{{PODS}}` Pods, total CPU requests `{{REQCPU}}`, and total memory requests `{{REQMEM}}`.
2. A LimitRange `tenant-limits` for containers:
   - default request: cpu `{{DEFCPU}}`, memory `{{DEFMEM}}`
   - default limit: cpu `500m`, memory `{{MAXMEM}}`
   - maximum memory per container: `{{MAXMEM}}`
3. Create a Pod `quota-test` in `{{NS}}` (image `nginx`) **without** any resources section, and make sure it runs.
