Use context: `kubectl config use-context lab-main`

Node `{{NODE}}` reports `NotReady`. The kubelet service itself has not been disabled.

Find the root cause and fix it. The node must be `Ready` and stay `Ready` after a reboot.
Use `ssh {{NODE}}`, then `sudo -i`.
