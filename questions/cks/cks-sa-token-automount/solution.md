# Solution

```bash
kubectl -n {{NS}} exec deploy/{{APP}} -- ls /var/run/secrets/kubernetes.io/serviceaccount/   # ca.crt namespace token
```
<!-- MODE=serviceaccount -->
```bash
kubectl -n {{NS}} patch sa {{SA}}  -p '{"automountServiceAccountToken": false}'
kubectl -n {{NS}} patch sa default -p '{"automountServiceAccountToken": false}'
kubectl -n {{NS}} rollout restart deploy {{APP}}     # running pods keep their token until recreated
```
<!-- /MODE -->
<!-- MODE=pod -->
```yaml
# kubectl -n {{NS}} edit deploy {{APP}}
spec:
  template:
    spec:
      serviceAccountName: {{SA}}
      automountServiceAccountToken: false     # pod level: wins over the ServiceAccount setting
```
<!-- /MODE -->
```bash
kubectl -n {{NS}} exec deploy/{{APP}} -- ls /var/run/secrets/kubernetes.io/serviceaccount/   # No such file or directory
```

**Giải thích:**
- Token gắn tự động là token thật của ServiceAccount. Kẻ tấn công chiếm được container có thể dùng nó để gọi API server.
- `automountServiceAccountToken` có thể đặt ở ServiceAccount hoặc ở Pod. **Giá trị ở Pod thắng.**
- Thay đổi chỉ áp dụng cho pod **mới**. Pod đang chạy phải tạo lại (rollout restart).
