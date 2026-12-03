Use context: `kubectl config use-context lab-main`

Deployment `{{APP}}` in namespace `{{NS}}` must become **immutable** at runtime:

- the container's root filesystem must be **read-only**
- the container must run as user ID `{{RUNAS}}` and must not be able to gain more privileges
- the application writes its working data to `{{DIR}}`, and must keep working: give it an `emptyDir` volume there

All replicas must be running and healthy with the new settings.
