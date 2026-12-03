Use context: `kubectl config use-context lab-main`

Deployment `{{APP}}` in namespace `{{NS}}` writes its log to `{{LOGDIR}}/{{LOGFILE}}`, inside a shared `emptyDir` volume named `logs`.

Add a **native sidecar container** (Kubernetes sidecar feature: an init container that keeps running for the Pod's lifetime) to the Deployment:
- name: `{{SIDE}}`
- image: `busybox`
- command: `sh -c "tail -F {{LOGDIR}}/{{LOGFILE}}"`
- mounts the `logs` volume at `{{LOGDIR}}`

After the rollout, `kubectl logs -n {{NS}} deploy/{{APP}} -c {{SIDE}}` must show the application's log lines.
Do not change the main container.
