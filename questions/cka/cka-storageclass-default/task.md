Use context: `kubectl config use-context lab-main`

1. Create a StorageClass `{{SC}}` that uses the same provisioner as the existing StorageClass `local-path`, with:
   - reclaim policy `Retain`
   - volume binding mode `WaitForFirstConsumer`
2. Make `{{SC}}` the **only** default StorageClass of the cluster.
3. In namespace `{{NS}}`, create a PVC `{{PVC}}` (`{{SIZE}}`, ReadWriteOnce) **without** `storageClassName`, and a Pod `consumer`
   (image `busybox`, command `sleep 3600`) that mounts it at `/data`.
