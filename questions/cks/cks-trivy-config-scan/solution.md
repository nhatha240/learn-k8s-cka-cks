# Solution

```bash
trivy config --severity {{SEVS}} {{DIR}}
#  KSV-0010 Access to host PID / KSV-0009 host network / KSV-0008 host IPC   HIGH
#  KSV-0014 Root file system is not read-only                                HIGH
#  KSV-0017 Privileged                                                       HIGH
#  KSV-0118 Default security context configured                              HIGH
<!-- SEVS=MEDIUM,HIGH,CRITICAL -->
#  KSV-0001 Can elevate its own privileges / KSV-0012 Runs as root / KSV-0104 Seccomp disabled   MEDIUM
<!-- /SEVS -->
```
The fixed pod template:
```yaml
    spec:
      # {{HOSTNS}}: true            <- removed
      securityContext:
        runAsNonRoot: true
        runAsUser: 10001
        runAsGroup: 10001
        seccompProfile: {type: RuntimeDefault}
      containers:
      - name: app
        securityContext:            # privileged / runAsUser: 0 removed
          allowPrivilegeEscalation: false
          readOnlyRootFilesystem: true
          capabilities: {drop: ["ALL"]}
```
```bash
trivy config --severity {{SEVS}} {{DIR}}     # Failures: 0
kubectl apply -f {{DIR}}/deploy.yaml
```

**Giải thích:**
- `trivy config` (trước đây là `trivy fs --scanners misconfig`) quét YAML, Helm, Dockerfile, Terraform **trước khi** chúng tới cluster. Nên chạy trong CI.
- Mỗi phát hiện có mã (`KSV-xxxx`) và link tài liệu. Hãy đọc đúng mã lỗi rồi sửa, đừng đoán.
- `busybox sleep` không cần ghi gì, nên `readOnlyRootFilesystem: true` là an toàn. Ứng dụng thật thì cấp thêm `emptyDir` cho chỗ cần ghi.
