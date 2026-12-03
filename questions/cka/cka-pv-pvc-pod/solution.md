# Solution

```yaml
apiVersion: v1
kind: PersistentVolume
metadata: {name: {{PV}}}
spec:
  capacity: {storage: {{SIZE}}}
  accessModes: [{{MODE}}]
  storageClassName: {{SC}}
  persistentVolumeReclaimPolicy: Retain
  hostPath: {path: {{HOSTDIR}}}
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: {{PVC}}, namespace: {{NS}}}
spec:
  accessModes: [{{MODE}}]
  storageClassName: {{SC}}
  resources: {requests: {storage: {{SIZE}}}}
---
apiVersion: v1
kind: Pod
metadata: {name: {{POD}}, namespace: {{NS}}}
spec:
  containers:
  - {name: main, image: busybox, command: [sleep, "3600"], volumeMounts: [{name: data, mountPath: {{MOUNT}}}]}
  volumes: [{name: data, persistentVolumeClaim: {claimName: {{PVC}}}}]
```

**Giải thích:**
- PVC chỉ bind vào một PV khi **storageClassName**, **accessModes** và dung lượng khớp nhau: PV ≥ request.
- Bỏ trống `storageClassName` trên PVC thì StorageClass mặc định (`local-path`) sẽ tự tạo một volume khác, và PVC không bind vào PV của bạn. Đây là lỗi hay gặp nhất.
- PV là tài nguyên cluster-scoped nên không có namespace. PVC thì có namespace.
- Muốn chắc chắn bind đúng PV, có thể thêm `volumeName: {{PV}}` vào PVC.
