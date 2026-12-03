Use context: `kubectl config use-context lab-main`

Pods in the cluster can no longer reach Services by name. For example, `http://{{SVC}}.{{NS}}.svc.cluster.local:{{PORT}}` fails from inside a Pod, but the Service's ClusterIP works.

Find out why cluster DNS is broken and fix it. Do not reinstall CoreDNS and do not delete the `kube-dns` Service.
