# Solution

```yaml
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicy
metadata: {name: {{POL}}}
spec:
  failurePolicy: Fail
  matchConstraints:
    resourceRules:
    - apiGroups: [""]
      apiVersions: ["v1"]
      operations: [CREATE, UPDATE]
      resources: [pods]
  validations:
  - expression: >-
      object.spec.containers.all(c, c.image.startsWith('{{ALLOWED}}')) &&
      (!has(object.spec.initContainers) ||
       object.spec.initContainers.all(c, c.image.startsWith('{{ALLOWED}}')))
    message: "images must come from {{ALLOWED}}"
---
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicyBinding
metadata: {name: {{POL}}}
spec:
  policyName: {{POL}}
  validationActions: [Deny]
  matchResources:
    namespaceSelector:
      matchLabels: {image-policy: enforced}
```
```bash
kubectl label ns {{NS}} {{LABEL}}
kubectl -n {{NS}} run t --image=nginx --dry-run=server     # denied ... images must come from {{ALLOWED}}
```

**Giải thích:**
- ValidatingAdmissionPolicy (GA từ 1.30) chạy biểu thức CEL **ngay trong API server**, không cần dựng webhook riêng.
- Policy định nghĩa *luật*. Binding quyết định luật áp cho *đâu* và *làm gì* (`Deny`, `Warn`, `Audit`). Thiếu binding thì policy không có hiệu lực.
- `has(object.spec.initContainers)`: trường không tồn tại thì truy cập trực tiếp sẽ báo lỗi, nên phải kiểm tra trước.
- Kiểm tra trên **Pod** thì chặn được mọi đường tạo pod (Deployment, Job, `kubectl run`). Lỗi sẽ hiện trong events của ReplicaSet.
