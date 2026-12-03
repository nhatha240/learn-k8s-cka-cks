Use context: `kubectl config use-context lab-main`

In namespace `{{NS}}`, create:
1. A headless Service `{{SVC}}` (port 80, selector `app={{STS}}`).
2. A StatefulSet `{{STS}}` with 2 replicas, image `nginx`, governed by Service `{{SVC}}`. Each replica gets **its own** PersistentVolumeClaim
   named `data-{{STS}}-<ordinal>` (`{{SIZE}}`, ReadWriteOnce, StorageClass `local-path`), mounted at `{{MOUNT}}`.

Data a replica writes to `{{MOUNT}}` must survive the deletion of its Pod.
