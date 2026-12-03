Use context: `kubectl config use-context lab-main`

Node `{{NODE}}` listens on TCP port `{{PORT}}` on all interfaces. This is not part of Kubernetes and must go.

1. Find the **systemd service** behind the process listening on port `{{PORT}}`. Write the unit name (for example `foo.service`) into `{{OUT}}` on `lab-main-cp`.
2. Stop the service and make sure it does **not** start again at boot.
3. Delete the executable that the service runs.

Do not stop anything else (the kubelet and containerd must keep running).
