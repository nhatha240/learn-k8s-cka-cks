# Solution

```bash
kubectl -n {{NS}} get pods                       # STATUS column tells you where to look
kubectl -n {{NS}} describe pod -l app={{APP}}    # Events at the bottom
kubectl -n {{NS}} logs deploy/{{APP}} --previous # logs of the crashed container
```
<!-- FAULT=cm-key -->
Status `CreateContainerConfigError`, event `couldn't find key app_mode in ConfigMap {{NS}}/{{CM}}`.
```bash
kubectl -n {{NS}} get cm {{CM}} -o yaml          # the key is "mode"
kubectl -n {{NS}} edit deploy {{APP}}            # env[0].valueFrom.configMapKeyRef.key: mode
```
<!-- /FAULT -->
<!-- FAULT=command -->
Status `RunContainerError` / `CrashLoopBackOff`: `exec: "nginx-server": executable file not found in $PATH`.
Remove the `command:` override, so the image's default entrypoint runs nginx:
```bash
kubectl -n {{NS}} edit deploy {{APP}}            # delete the "command:" line
```
<!-- /FAULT -->
<!-- FAULT=liveness-port -->
The Pods run but keep restarting. Events: `Liveness probe failed: ... dial tcp <ip>:8080: connect: connection refused`, because nginx listens on 80:
```bash
kubectl -n {{NS}} edit deploy {{APP}}            # livenessProbe.httpGet.port: 80
```
<!-- /FAULT -->

**Giải thích:** nhìn cột STATUS để đoán đúng chỗ cần xem:

| STATUS | Nguyên nhân | Xem ở đâu |
|---|---|---|
| `CreateContainerConfigError` | thiếu ConfigMap/Secret hoặc key | `describe` |
| `RunContainerError` / `CrashLoopBackOff` | lệnh sai hoặc ứng dụng chết | `logs --previous` |
| Running nhưng `RESTARTS` tăng dần | probe sai | Events: Liveness probe failed |
| `ImagePullBackOff` | sai tên/tag image | `describe` |
