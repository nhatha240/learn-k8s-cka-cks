# Solution

```bash
kubectl get clusterrolebindings -o wide | grep -E 'cluster-admin' | grep '{{NS}}/'
# or exact, with jq:
kubectl get clusterrolebindings -o json | jq -r '.items[]
  | select(.roleRef.name=="cluster-admin")
  | .metadata.name as $b | .subjects[]?
  | select(.kind=="ServiceAccount" and .namespace=="{{NS}}")
  | "\($b) \(.namespace):\(.name)"'
```
```bash
# write the "<namespace>:<name>" column, sorted
... | awk '{print $2}' | sort > {{OUT}}
kubectl delete clusterrolebinding <each binding found above>
kubectl auth can-i '*' '*' --as=system:serviceaccount:{{NS}}:<name>    # no
```

**Giải thích:**
- Cột `SERVICEACCOUNTS` của `kubectl get clusterrolebindings -o wide` có dạng `namespace/name`. Chỉ xoá binding trỏ tới `cluster-admin`; các binding `view`/`edit` không phải đối tượng của đề.
- Một binding có thể có nhiều subject. Ngoài đời, nếu binding còn subject hợp lệ khác thì nên `kubectl edit` bỏ subject đó thay vì xoá cả binding.
