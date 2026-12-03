Use context: `kubectl config use-context lab-main`

Falco (systemd service `falco` on `lab-main-w1` and `lab-main-w2`) reports that a container keeps **reading a sensitive file**.
It belongs to one of the Deployments in namespace `{{NS}}`.

1. Use the Falco alerts (`journalctl -u falco` on the workers) to find the Deployment. Write its name into `{{OUT}}` on `lab-main-cp`.
2. Scale that Deployment to `0` replicas. Leave the others running.
