# Solution

```bash
kubectl -n {{NS}} get endpointslices -l kubernetes.io/service-name={{APP}}   # empty, or wrong port?
kubectl -n {{NS}} get svc {{APP}} -o yaml
kubectl -n {{NS}} get pods --show-labels
kubectl -n {{NS}} get deploy {{APP}} -o jsonpath='{.spec.template.spec.containers[0].ports}'
```
<!-- FAULT=selector -->
The selector requires `tier: frontend`, but the Pods are labelled `tier: backend`, so there are **no endpoints**. Fix the selector (or drop `tier`):
```bash
kubectl -n {{NS}} edit svc {{APP}}    # selector: {app: {{APP}}, tier: backend}
```
<!-- /FAULT -->
<!-- FAULT=target-port -->
The endpoints exist, but `targetPort: 8080`. The container listens on **5678**:
```bash
kubectl -n {{NS}} edit svc {{APP}}    # targetPort: 5678   (or: targetPort: http)
```
<!-- /FAULT -->
<!-- FAULT=named-port -->
`targetPort: web` refers to a port **name** that the container does not define. The container port is named `http`:
```bash
kubectl -n {{NS}} edit svc {{APP}}    # targetPort: http
```
<!-- /FAULT -->

**Giải thích:**
- Service không có endpoint thì **selector không khớp label của pod**.
- Có endpoint mà vẫn không kết nối được thì **targetPort sai**. targetPort có thể là số hoặc **tên** port khai báo trong container.
- `kubectl get endpointslices` (hoặc `kubectl get ep`) là lệnh debug Service quan trọng nhất.
