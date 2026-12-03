# Solution

`{{DIR}}/Dockerfile`:
```dockerfile
FROM {{BASE}}
WORKDIR /app
COPY build/{{APP}} /app/{{APP}}
EXPOSE 8080
USER {{RUNAS}}
CMD ["/app/{{APP}}"]
```
`{{DIR}}/deploy.yaml`, the pod template:
```yaml
    spec:
      # hostNetwork: true                <- removed
      securityContext:
        runAsNonRoot: true
        runAsUser: {{RUNAS}}
        seccompProfile: {type: RuntimeDefault}
      containers:
      - name: app
        image: {{IMG_BUSYBOX}}
        command: ["sleep", "infinity"]
        securityContext:
          allowPrivilegeEscalation: false   # privileged / runAsUser: 0 removed
          capabilities: {drop: ["ALL"]}
```
```bash
kubectl apply --dry-run=server -f {{DIR}}/deploy.yaml   # no "Warning: would violate PodSecurity"
kubectl apply -f {{DIR}}/deploy.yaml
```

**Giải thích:**
- `:latest` (hoặc không ghi tag) nghĩa là mỗi lần build có thể lấy một base image khác. Phải pin phiên bản, tốt nhất là pin digest.
- `ENV`/`ARG` chứa secret sẽ nằm vĩnh viễn trong layer của image: ai pull được image là đọc được (`docker history`, `docker inspect`). Secret phải truyền lúc chạy (Secret của Kubernetes).
- `USER` cuối cùng quyết định user khi container chạy. `USER root` ở cuối làm mất tác dụng mọi bước hạ quyền trước đó.
- `kubectl apply --dry-run=server` cho API server tự đánh giá manifest theo Pod Security Standard đang bật ở namespace. Đây là cách "phân tích tĩnh" nhanh nhất.
