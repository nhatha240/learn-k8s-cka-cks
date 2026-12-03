# Solution

```bash
kubectl -n {{NSGW}} get gateway shared -o yaml      # allowedRoutes: from: Selector, {{LKEY}}=granted
kubectl label ns {{NSAPP}} {{LKEY}}=granted          # 1) let the Gateway accept routes from our namespace
```
```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: {{ROUTE}}, namespace: {{NSAPP}}}
spec:
  parentRefs: [{name: shared, namespace: {{NSGW}}}]
  hostnames: ["{{HOST}}"]
  rules:
  - backendRefs: [{name: api, namespace: {{NSBACK}}, port: {{PORT}}}]
---
# 2) the OWNER of the Service (namespace {{NSBACK}}) must allow the cross-namespace reference
apiVersion: gateway.networking.k8s.io/v1beta1
kind: ReferenceGrant
metadata: {name: allow-{{NSAPP}}-routes, namespace: {{NSBACK}}}
spec:
  from: [{group: gateway.networking.k8s.io, kind: HTTPRoute, namespace: {{NSAPP}}}]
  to:   [{group: "", kind: Service, name: api}]
```
```bash
kubectl -n {{NSAPP}} describe httproute {{ROUTE}}   # Accepted=True, ResolvedRefs=True
```

**Giải thích:** Gateway API tách quyền theo vai trò, nên có **hai cửa** phải mở:
1. **Route → Gateway**: Gateway quyết định nhận route từ namespace nào (`allowedRoutes`). Nếu cửa này đóng, trạng thái là `Accepted=False`, `NotAllowedByListeners`.
2. **Route → Service khác namespace**: chủ của **Service** phải tạo `ReferenceGrant` trong namespace của Service. Nếu thiếu, trạng thái là `ResolvedRefs=False`, `RefNotPermitted`.

Hãy đọc `status.parents[].conditions`, đó là công cụ debug chính.
