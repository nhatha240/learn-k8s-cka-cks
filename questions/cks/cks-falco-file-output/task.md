Use context: `kubectl config use-context lab-main`

Configure Falco on `{{NODE}}` (`/etc/falco/falco.yaml`, service `falco`) so that:
- alerts are formatted as **JSON**
- alerts are **also** written to the file `{{FILE}}` (create the directory if needed)
- only alerts with priority **`{{PRIO}}` or higher** are emitted

Falco must be running with the new configuration. Verify by reading `/etc/shadow` from a container on `{{NODE}}`.
