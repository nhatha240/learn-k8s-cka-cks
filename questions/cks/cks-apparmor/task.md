Use context: `kubectl config use-context lab-main`

On node `{{NODE}}` the AppArmor profile file `{{SRC}}` exists, but the profile is **not loaded**.

1. Load the profile on `{{NODE}}` in **enforce** mode (`ssh {{NODE}}`, `sudo -i`).
2. Create Pod `{{POD}}` in namespace `{{NS}}` with image `{{IMG_BUSYBOX}}`, command `sleep 3600`, scheduled on `{{NODE}}`,
   whose container runs confined by this profile. Use the `securityContext.appArmorProfile` field (not the deprecated annotation).

<!-- MODE=write -->
Check: writing a file inside the container (`touch /tmp/x`) must be denied.
<!-- /MODE -->
<!-- MODE=network -->
Check: network access from the container (`wget -T2 kubernetes.default`) must be denied.
<!-- /MODE -->
