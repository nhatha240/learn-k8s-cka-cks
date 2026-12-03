# Solution

```bash
kubectl get priorityclass                     # ignore system-cluster-critical / system-node-critical
kubectl get pc -o custom-columns=NAME:.metadata.name,VALUE:.value --sort-by=.value
<!-- MODE=below-system -->
kubectl create priorityclass {{PC}} --value=<highest user-defined - 1> --preemption-policy=PreemptLowerPriority
<!-- /MODE -->
<!-- MODE=above-existing -->
kubectl create priorityclass {{PC}} --value=<highest user-defined + 1000> --preemption-policy=PreemptLowerPriority
<!-- /MODE -->
kubectl -n {{NS}} patch deploy {{APP}} -p '{"spec":{"template":{"spec":{"priorityClassName":"{{PC}}"}}}}'
kubectl -n {{NS}} get pods -o custom-columns=NAME:.metadata.name,PRIO:.spec.priority
```

**Giải thích:**
- PriorityClass là tài nguyên cluster-scoped. Giá trị càng cao thì pod càng được ưu tiên khi xếp lịch. Khi thiếu tài nguyên, pod ưu tiên cao có thể **preempt** (đẩy ra) pod ưu tiên thấp hơn.
- Các class `system-*` có giá trị rất lớn (~2 tỷ), chỉ dành cho thành phần hệ thống. Đề yêu cầu bỏ qua chúng.
- `priorityClassName` nằm trong **pod template**, nên sửa xong thì Deployment rollout lại pod mới.
