Use context: `kubectl config use-context lab-main`

PersistentVolume `{{PV}}` (reclaim policy `Retain`, StorageClass `archive`) holds important data. Its old claim in namespace `{{NSOLD}}`
was deleted, so the PV is now `Released`.

Make the data available again in namespace `{{NSNEW}}`:
1. Create a PVC `{{PVC}}` in `{{NSNEW}}` that binds to **this** PV. Do not delete or recreate the PV.
2. Create a Pod `reader` in `{{NSNEW}}` (image `busybox`, command `sleep 3600`) that mounts the claim at `/archive`.

The file `/archive/record.txt` must be readable from the Pod.
