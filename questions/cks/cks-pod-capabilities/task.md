Use context: `kubectl config use-context lab-main`

Deployment `{{APP}}` in namespace `{{NS}}` runs a small web server on port `{{PORT}}` (Service `{{APP}}`, port `80`).
Its container currently has the container runtime's full default set of Linux capabilities.

Harden the container:
- drop **all** capabilities and add back **only** the one it needs to listen on a port below 1024
- privilege escalation must be disabled

The web server must keep answering through the Service.
