Use context: `kubectl config use-context lab-main`

A seccomp profile is ready on node `{{NODE}}` at `{{SRC}}`.

1. Install it on `{{NODE}}` so the kubelet can use it as the **Localhost** profile `profiles/{{PROFILE}}`
   (the kubelet's seccomp root is `/var/lib/kubelet/seccomp`).
2. Create Pod `{{POD}}` in namespace `{{NS}}` (image `{{IMG_BUSYBOX}}`, command `sleep 3600`) on `{{NODE}}` that uses this profile.
3. Deployment `{{DEP}}` in `{{NS}}` runs **unconfined**. Change it so its pods use the container runtime's **default** seccomp profile.

<!-- MODE=mkdir -->
Check: `mkdir /tmp/x` inside `{{POD}}` must fail with `Operation not permitted`.
<!-- /MODE -->
<!-- MODE=chmod -->
Check: `chmod 777 /tmp` inside `{{POD}}` must fail with `Operation not permitted`.
<!-- /MODE -->
