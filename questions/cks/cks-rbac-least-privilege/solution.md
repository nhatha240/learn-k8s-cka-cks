# Solution

Find what the ServiceAccount can do today, and where it comes from:
```bash
kubectl auth can-i --list -n {{NS}} --as=system:serviceaccount:{{NS}}:{{SA}}
kubectl get rolebindings -n {{NS}} -o wide
kubectl get clusterrolebindings -o wide | grep {{SA}}
```
```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata: {name: {{ROLE}}, namespace: {{NS}}}
rules:
- apiGroups: [""]
  resources: [{{RES}}]
  verbs: [get, list, watch]
- apiGroups: [apps]
  resources: [deployments]
  verbs: [get, create, update, patch]
```
```bash
kubectl -n {{NS}} create rolebinding {{ROLE}} --role={{ROLE}} --serviceaccount={{NS}}:{{SA}}
<!-- MODE=rolebinding -->
kubectl -n {{NS}} delete rolebinding {{OLD}}       # it bound ClusterRole "admin" inside the namespace
<!-- /MODE -->
<!-- MODE=clusterrolebinding -->
kubectl delete clusterrolebinding {{OLD}}          # it bound ClusterRole "edit" in EVERY namespace
<!-- /MODE -->
kubectl auth can-i delete deployments -n {{NS}} --as=system:serviceaccount:{{NS}}:{{SA}}   # no
```

**Giải thích:**
- RBAC chỉ có cộng quyền, không có "deny". Vì vậy muốn bớt quyền thì phải **xoá** binding cũ, thêm Role nhỏ hơn không có tác dụng.
- ClusterRoleBinding cấp quyền ở **mọi** namespace. RoleBinding (kể cả khi trỏ tới một ClusterRole) chỉ cấp quyền trong namespace của nó.
- `kubectl auth can-i --list --as=...` là cách nhanh nhất để xem kết quả cuối cùng.
