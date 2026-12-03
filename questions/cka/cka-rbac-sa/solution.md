# Solution

```bash
kubectl config use-context lab-main
kubectl -n {{NS}} create sa {{SA}}
kubectl -n {{NS}} create role {{ROLE}} --verb={{VERBS_CSV}} --resource={{RES}}
kubectl -n {{NS}} create rolebinding {{RB}} --role={{ROLE}} --serviceaccount={{NS}}:{{SA}}
# verify
kubectl auth can-i --list -n {{NS}} --as=system:serviceaccount:{{NS}}:{{SA}}
```

**Giải thích:** Role và RoleBinding chỉ có hiệu lực trong một namespace. Đó là cách cấp quyền tối thiểu.
- Không dùng ClusterRoleBinding: nó cấp quyền trên mọi namespace.
- Dùng `kubectl auth can-i ... --as=system:serviceaccount:<ns>:<sa>` để kiểm tra quyền của SA mà không cần token.
- `--serviceaccount` có dạng `<namespace>:<tên>`. Hay nhầm chỗ này với `--user`.
