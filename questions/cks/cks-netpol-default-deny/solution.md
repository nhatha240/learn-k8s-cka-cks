# Solution

Policies are additive: a pod is allowed a connection if **any** policy that selects it allows it.
So the pattern is one "deny everything" policy plus small "allow" policies.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: {{DENY}}, namespace: {{NS}}}
spec:
  podSelector: {}                 # every pod in the namespace
  policyTypes: [Ingress, Egress]  # no ingress/egress rules = deny all
  egress:                         # ...except DNS
  - to: [{namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: kube-system}}}]
    ports: [{protocol: UDP, port: 53}, {protocol: TCP, port: 53}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: {{ALLOW}}, namespace: {{NS}}}
spec:
  podSelector: {matchLabels: {app: {{API}}}}
  policyTypes: [Ingress]
  ingress:
  - from: [{podSelector: {matchLabels: {app: {{FRONT}}}}}]
    ports: [{protocol: TCP, port: {{PORT}}}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: {{ALLOW}}-egress, namespace: {{NS}}}
spec:
  podSelector: {matchLabels: {app: {{FRONT}}}}
  policyTypes: [Egress]
  egress:
  - to: [{podSelector: {matchLabels: {app: {{API}}}}}]
    ports: [{protocol: TCP, port: {{PORT}}}]
```

**Giải thích:**
- Với default-deny cả hai chiều, một kết nối `{{FRONT}}` → `{{API}}` cần **hai** quyền: egress ở phía `{{FRONT}}` và ingress ở phía `{{API}}`. Hay quên phần egress.
- `podSelector: {}` chọn mọi pod trong namespace. Nếu thiếu `policyTypes: [Egress]` thì egress vẫn mở.
- DNS (port 53 tới `kube-system`) phải mở riêng, nếu không thì tên Service không phân giải được và mọi thứ "trông như bị chặn".
- Kiểm tra: `kubectl -n {{NS}} exec deploy/{{FRONT}} -- wget -qO- -T2 {{API}}:{{PORT}}`.
