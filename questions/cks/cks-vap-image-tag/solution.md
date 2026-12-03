# Solution

```yaml
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicy
metadata: {name: {{POL}}}
spec:
  failurePolicy: Fail
  matchConstraints:
    resourceRules:
    - {apiGroups: [apps], apiVersions: [v1], operations: [CREATE, UPDATE], resources: [deployments]}
  validations:
<!-- MODE=tag -->
  - expression: >-
      object.spec.template.spec.containers.all(c,
        c.image.contains('@') ||
        (!c.image.endsWith(':latest') &&
         c.image.substring(c.image.lastIndexOf('/') + 1).contains(':')))
<!-- /MODE -->
<!-- MODE=digest -->
  - expression: >-
      object.spec.template.spec.containers.all(c, c.image.contains('@sha256:'))
<!-- /MODE -->
    message: "{{MSG}}"
---
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicyBinding
metadata: {name: {{POL}}}
spec:
  policyName: {{POL}}
  validationActions: [Deny]
  matchResources:
    namespaceSelector:
      matchLabels: {kubernetes.io/metadata.name: {{NS}}}    # every namespace has this label automatically
```
```bash
kubectl -n {{NS}} create deploy t --image=nginx:latest --dry-run=server
```

**Giải thích:**
<!-- MODE=tag -->
- Chỉ kiểm tra `contains(':')` thì **sai** với `registry.lab:5000/team/app`: dấu `:` đó là cổng của registry, không phải tag.
  Vì vậy phải xét phần **sau dấu `/` cuối cùng**.
<!-- /MODE -->
<!-- MODE=digest -->
- Chỉ digest mới cố định nội dung image. Tag (kể cả `:1.31.10`) có thể bị đẩy đè trong registry.
<!-- /MODE -->
- `kubernetes.io/metadata.name` là nhãn mà Kubernetes tự gắn cho mọi namespace, nên dùng được để nhắm đúng một namespace.
