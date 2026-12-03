# Solution

```yaml
# kubectl -n {{NS}} edit deploy {{APP}}
    spec:
      containers:
      - name: app
        # env: ... {{ENVN}} ...     <- delete this block
        volumeMounts:
        - name: db-secret
          mountPath: {{MOUNT}}
          readOnly: true
      volumes:
      - name: db-secret
        secret:
          secretName: {{SECRET}}
```
```bash
kubectl -n {{NS}} rollout status deploy {{APP}}
kubectl -n {{NS}} exec deploy/{{APP}} -- env | grep -i pass     # nothing
kubectl -n {{NS}} exec deploy/{{APP}} -- cat {{MOUNT}}/{{KEY}}
```

**Giải thích:**
- Mỗi key của Secret thành một file trong thư mục mount, nằm trên **tmpfs** (RAM) của node, không ghi xuống đĩa.
- Secret mount bằng volume sẽ **tự cập nhật** khi Secret đổi. Biến môi trường thì không, phải restart pod.
- `readOnly: true` ngăn container ghi vào thư mục mount (với secret volume, kubelet vốn đã mount chỉ đọc, nhưng nên ghi rõ).
