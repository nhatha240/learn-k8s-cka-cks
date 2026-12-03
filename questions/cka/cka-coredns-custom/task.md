Use context: `kubectl config use-context lab-main`

Change the cluster DNS (CoreDNS) configuration:

<!-- MODE=hosts -->
Every Pod in the cluster must resolve `{{HOSTNAME_FQ}}` to `{{HOSTIP}}`. This is a host outside the cluster that is not in any DNS server.
<!-- /MODE -->
<!-- MODE=rewrite -->
Every Pod in the cluster must be able to use the name `{{ALIAS}}` for Service `backend` in namespace `{{NS}}`.
For example, `curl http://{{ALIAS}}:8080` must reach that Service.
<!-- /MODE -->

Normal cluster DNS (for example `kubernetes.default.svc.cluster.local`) and external names must keep working.
