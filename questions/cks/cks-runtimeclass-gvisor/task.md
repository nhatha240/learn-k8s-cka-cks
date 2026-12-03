Use context: `kubectl config use-context lab-main`

The worker nodes have the gVisor runtime installed. containerd knows it under the handler name `runsc`.

1. Create a RuntimeClass named `{{RC}}` that uses the handler `runsc`.
2. Deployment `{{APP}}` in namespace `{{NS}}` runs untrusted code. Change it so that all its pods run in the gVisor sandbox via `{{RC}}`.

All replicas must be running.
