# Solution

```bash
kubectl -n {{NS}} create secret tls {{SECRET}} --cert={{CERTDIR}}/tls.crt --key={{CERTDIR}}/tls.key
```
```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: {{GW}}, namespace: {{NS}}}
spec:
  gatewayClassName: cilium
  listeners:
  - name: https
    protocol: HTTPS
    port: 443
    hostname: {{HOST}}
    tls:
      mode: Terminate
      certificateRefs: [{kind: Secret, name: {{SECRET}}}]
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: {{ROUTE}}, namespace: {{NS}}}
spec:
  parentRefs: [{name: {{GW}}}]
  hostnames: [{{HOST}}]
  rules:
  - backendRefs: [{name: {{APP}}, port: 80}]
```
```bash
IP=$(kubectl -n {{NS}} get svc cilium-gateway-{{GW}} -o jsonpath='{.spec.clusterIP}')
curl --cacert {{CERTDIR}}/tls.crt --resolve {{HOST}}:443:$IP https://{{HOST}}/
```

**Giải thích:**
- `mode: Terminate`: Gateway giải mã TLS rồi gửi HTTP thường tới Service. `Passthrough` thì để pod tự giải mã.
- Secret phải nằm **cùng namespace** với Gateway. Nếu khác namespace thì cần thêm ReferenceGrant.
- Không khai báo listener HTTP nào thì Gateway không mở cổng 80, nên không có đường plaintext.
- `--resolve` buộc curl gửi đúng SNI `{{HOST}}`. Nếu gọi thẳng bằng IP, Gateway không biết dùng chứng chỉ nào.
