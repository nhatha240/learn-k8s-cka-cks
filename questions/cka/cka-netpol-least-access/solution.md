# Solution

<!-- MODE=ingress -->
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: {{NP}}, namespace: {{NS}}}
spec:
  podSelector: {matchLabels: {app: {{API}}}}
  policyTypes: [Ingress]
  ingress:
  - from: [{podSelector: {matchLabels: {app: {{CLIENT}}}}}]
    ports: [{protocol: TCP, port: {{PORT}}}]
```
**Giải thích:**
- `podSelector` ở `spec` chọn pod **được bảo vệ** (API). `from.podSelector` chọn pod **được phép gọi vào**.
- Thiếu `namespaceSelector` thì `from.podSelector` chỉ khớp pod **cùng namespace**. Vì vậy pod cùng label ở namespace khác vẫn bị chặn.
- Policy chỉ chọn pod API nên decoy không bị ảnh hưởng.
<!-- /MODE -->
<!-- MODE=egress -->
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: {{NP}}, namespace: {{NS}}}
spec:
  podSelector: {matchLabels: {app: {{CLIENT}}}}
  policyTypes: [Egress]
  egress:
  - to: [{podSelector: {matchLabels: {app: {{API}}}}}]
    ports: [{protocol: TCP, port: {{PORT}}}]
  - to: [{namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: kube-system}}}]
    ports: [{protocol: UDP, port: 53}, {protocol: TCP, port: 53}]
```
**Giải thích:**
- Khi có policy Egress, mọi traffic đi ra không khớp rule đều bị chặn, **kể cả DNS**. Phải thêm rule cho phép port 53 tới kube-system, nếu không thì gọi `{{API}}` theo tên Service sẽ không phân giải được.
- Port trong rule là port của **pod** (targetPort), không phải port của Service. Bài này hai port trùng nhau.
- Label `kubernetes.io/metadata.name` được Kubernetes tự gắn cho mọi namespace.
<!-- /MODE -->
