# Solution

```bash
kubectl drain {{NODE}} --ignore-daemonsets --delete-emptydir-data --force
kubectl get pods -A -o wide --field-selector spec.nodeName={{NODE}}   # only DaemonSet / static pods left
kubectl uncordon {{NODE}}
```

**Giải thích:**
- `drain` = `cordon` (đánh dấu unschedulable) cộng **evict** các pod.
- `drain` từ chối chạy trong 3 trường hợp, mỗi trường hợp cần một cờ riêng:
  - **DaemonSet pod** → `--ignore-daemonsets`.
  - **emptyDir** → `--delete-emptydir-data` (dữ liệu sẽ mất).
  - **Pod không có controller** → `--force` (pod bị xóa hẳn, không ai tạo lại).
- `uncordon` không kéo pod quay lại node. Pod chỉ chuyển về khi được tạo mới, nên các replica vẫn nằm ở node khác.
