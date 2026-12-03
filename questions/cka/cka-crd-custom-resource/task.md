Use context: `kubectl config use-context lab-main`

1. Write the names of **all** CustomResourceDefinitions whose API group is exactly `{{GROUPQ}}` into `{{OUT}}` on `lab-main-cp`,
   one per line, sorted alphabetically.
2. A CRD for the kind `BackupPolicy` (group `ops.lab.io`) is installed. Find its resource name, its version and its schema,
   then create a `BackupPolicy` named `{{CRNAME}}` in namespace `{{NS}}` with:
   - schedule `{{SCHEDULE}}`
   - retention of `{{RETENTION}}` days
   - target `etcd`
