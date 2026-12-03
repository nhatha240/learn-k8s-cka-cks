# Solution

```yaml
# kubectl -n {{NS}} edit deploy {{APP}}
    spec:
      containers:
      - name: app
        securityContext:
          readOnlyRootFilesystem: true
          runAsUser: {{RUNAS}}
          runAsNonRoot: true
          allowPrivilegeEscalation: false
        volumeMounts:
        - {name: work, mountPath: {{DIR}}}
      volumes:
      - {name: work, emptyDir: {}}
```
```bash
kubectl -n {{NS}} rollout status deploy {{APP}}
kubectl -n {{NS}} exec deploy/{{APP}} -- touch /x            # Read-only file system
kubectl -n {{NS}} exec deploy/{{APP}} -- ls -l {{DIR}}       # heartbeat, owned by {{RUNAS}}
```

**Giải thích:**
- Root filesystem chỉ đọc thì kẻ tấn công không cài thêm công cụ và không sửa được binary trong container.
- Chỗ nào ứng dụng thật sự cần ghi thì cấp một `emptyDir` riêng. emptyDir mới tạo cho mọi user quyền ghi, nên UID {{RUNAS}} ghi được.
- Không có emptyDir, ứng dụng không tạo được `{{DIR}}` và bị CrashLoopBackOff. Xem `kubectl logs` để biết nó cần ghi vào đâu.
