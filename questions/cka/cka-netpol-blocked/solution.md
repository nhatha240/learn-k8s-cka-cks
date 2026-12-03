# Solution

The default-deny policy blocks **both directions**. Traffic only flows when the **egress** of the web Pod and the **ingress** of the DB Pod are both allowed:

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: {{NP}}, namespace: {{NS}}}
spec:
  podSelector: {}                 # or two separate policies
  policyTypes: [Ingress, Egress]
  ingress:
  - from: [{podSelector: {matchLabels: {app: {{WEB}}}}}]
    ports: [{protocol: TCP, port: {{PORT}}}]
  egress:
  - to: [{podSelector: {matchLabels: {app: {{DB}}}}}]
    ports: [{protocol: TCP, port: {{PORT}}}]
```

A tighter version uses two policies: ingress with `podSelector: app={{DB}}`, and egress with `podSelector: app={{WEB}}`.

**Giải thích:**
- NetworkPolicy là **cộng dồn**: nhiều policy cùng chọn một pod thì traffic được phép nếu **bất kỳ** policy nào cho phép. Vì vậy chỉ cần thêm policy mới, không phải sửa default-deny.
- Hay quên nhất: khi có deny Egress, phải mở cả **egress** ở phía client chứ không chỉ ingress ở phía server. DNS đã được `allow-dns` mở sẵn.
