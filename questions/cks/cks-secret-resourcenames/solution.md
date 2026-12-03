# Solution

```bash
kubectl -n {{NS}} create role {{ROLE}} --verb=get --resource=secrets --resource-name={{SECRET}}
kubectl -n {{NS}} create rolebinding {{ROLE}} --role={{ROLE}} --serviceaccount={{NS}}:{{SA}}

A=--as=system:serviceaccount:{{NS}}:{{SA}}
kubectl -n {{NS}} auth can-i get secret/{{SECRET}} $A    # yes
kubectl -n {{NS}} auth can-i list secrets $A             # no
```
```yaml
rules:
- apiGroups: [""]
  resources: [secrets]
  resourceNames: [{{SECRET}}]
  verbs: [get]
```

**Giải thích:**
- `resourceNames` giới hạn quyền vào từng object có tên cụ thể. Nó **không** áp được cho `list`/`watch`/`create`, vì các request đó không mang tên object. Đó là lý do chỉ cấp `get`.
- Nếu thêm `list` thì ServiceAccount sẽ đọc được **toàn bộ** Secret (kể cả giá trị) qua `kubectl get secrets -o yaml`.
