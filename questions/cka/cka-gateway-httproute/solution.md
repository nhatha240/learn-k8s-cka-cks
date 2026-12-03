# Solution

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: {{ROUTE}}, namespace: {{NS}}}
spec:
  parentRefs: [{name: {{GW}}}]
  hostnames: ["{{HOST}}"]
  rules:
  - matches:
    - headers: [{name: {{HDR}}, value: "{{HVAL}}"}]
    - path: {type: PathPrefix, value: {{PFX}}}        # needed! see below
      headers: [{name: {{HDR}}, value: "{{HVAL}}"}]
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
- **Bẫy thứ tự ưu tiên:** khi một request khớp nhiều rule, Gateway API so theo thứ tự:
  1. path Exact
  2. PathPrefix dài nhất
  3. method
  4. **số header match**
  5. query param

  **Path được so trước header.** Request `{{HDR}}: {{HVAL}}` tới `{{PFX}}` khớp cả rule header (path ngầm định `/`) lẫn rule `{{PFX}}`. Rule `{{PFX}}` thắng vì prefix dài hơn, nên request bị đưa nhầm tới `app-stable`.
- Cách sửa: thêm vào rule canary một match **vừa có path `{{PFX}}` vừa có header**. Match này cùng độ dài prefix với rule stable nhưng có nhiều header hơn, nên thắng.
- `parentRefs` gắn route vào Gateway. Nếu Gateway nằm ở namespace khác thì phải ghi `namespace` và listener phải có `allowedRoutes` cho phép.
- Cilium tạo service `cilium-gateway-<tên gateway>` cho mỗi Gateway.
