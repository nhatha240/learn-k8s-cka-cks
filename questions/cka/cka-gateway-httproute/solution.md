# Solution

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: {{ROUTE}}, namespace: {{NS}}}
spec:
  parentRefs: [{name: {{GW}}}]
  hostnames: ["{{HOST}}"]
  rules:
  - matches: [{headers: [{name: {{HDR}}, value: "{{HVAL}}"}]}]
    backendRefs: [{name: app-canary, port: {{PORT}}}]
  - matches: [{path: {type: PathPrefix, value: {{PFX}}}}]
    backendRefs: [{name: app-stable, port: {{PORT}}}]
```
```bash
kubectl -n {{NS}} get httproute {{ROUTE}} -o yaml   # status.parents[].conditions Accepted=True
IP=$(kubectl -n {{NS}} get svc cilium-gateway-{{GW}} -o jsonpath='{.spec.clusterIP}')
curl -H "Host: {{HOST}}" -H "{{HDR}}: {{HVAL}}" http://$IP/
```

**Giải thích:**
- Trong **một** `matches` item, các điều kiện được AND với nhau. Giữa các item trong danh sách `matches` thì là OR.
- Ở đây cần hai **rule** riêng: rule theo header không giới hạn path. Khi một request khớp nhiều rule, Gateway API ưu tiên rule cụ thể hơn: có header match thì thắng rule chỉ có path.
- `parentRefs` gắn route vào Gateway. Nếu Gateway nằm ở namespace khác thì phải ghi `namespace` và listener phải có `allowedRoutes` cho phép.
- Cilium tạo service `cilium-gateway-<tên gateway>` cho mỗi Gateway.
