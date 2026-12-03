# Solution

```bash
ls {{CHARTDIR}}
helm show values {{CHARTDIR}}/webapp-1.0.0.tgz | less     # discover the value names
helm list -n {{NS}}
```
<!-- MODE=install -->
```bash
helm install {{REL}} {{CHARTDIR}}/webapp-1.0.0.tgz -n {{NS}} \
  --set replicaCount={{REPLICAS}} --set service.type=NodePort
```
<!-- /MODE -->
<!-- MODE=upgrade -->
```bash
helm get values {{REL}} -n {{NS}}            # service.type: NodePort
helm upgrade {{REL}} {{CHARTDIR}}/webapp-2.0.0.tgz -n {{NS}} --reuse-values --set replicaCount={{REPLICAS}}
```
Without `--reuse-values` (or `-f` with the old values), Helm 3/4 **resets** every value you do not pass back to the chart defaults, so `service.type` would silently become `ClusterIP`.
<!-- /MODE -->
<!-- MODE=rollback -->
```bash
helm history {{REL}} -n {{NS}}               # rev 1 deployed->superseded, rev 2 = broken image
helm rollback {{REL}} 1 -n {{NS}}
helm history {{REL}} -n {{NS}}               # rev 3 "Rollback to 1"
```
<!-- /MODE -->

**Giải thích:**
- Release là một bản cài của chart. Mỗi lần `install`/`upgrade`/`rollback` tạo ra một **revision** mới.
- `helm rollback` không xóa revision lỗi, mà tạo revision mới có nội dung giống revision cũ.
- Trong lúc thi hãy dùng `helm show values` và `helm get values` để biết tên key, đừng đoán.
