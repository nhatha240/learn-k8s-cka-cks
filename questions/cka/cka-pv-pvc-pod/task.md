Use context: `kubectl config use-context lab-main`

1. Create a PersistentVolume `{{PV}}`: capacity `{{SIZE}}`, access mode `{{MODE}}`, storageClassName `{{SC}}`,
   hostPath `{{HOSTDIR}}`, reclaim policy `Retain`.
2. In namespace `{{NS}}`, create a PersistentVolumeClaim `{{PVC}}` that binds to **this** PV
   (request `{{SIZE}}`, same access mode and storage class).
3. Create a Pod `{{POD}}` in `{{NS}}` (image `busybox`, command `sleep 3600`) that mounts the claim at `{{MOUNT}}`.

The default StorageClass must not provision a different volume for this claim.
