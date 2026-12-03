# Solution

```bash
kubectl -n {{NS}} create ingress {{ING}} --class=cilium \
  --rule="{{HOST}}{{P1}}*={{S1}}:{{PORT1}}" \
  --rule="{{HOST}}{{P2}}*={{S2}}:{{PORT2}}"
# test via the shared Cilium ingress service
IP=$(kubectl -n kube-system get svc cilium-ingress -o jsonpath='{.spec.clusterIP}')
curl -H "Host: {{HOST}}" http://$IP{{P1}}
```

**Giải thích:**
- Trong `--rule`, dấu `*` ở cuối path nghĩa là `pathType: Prefix`. Không có `*` thì là `Exact`.
- Port trong rule là **port của Service** (`{{PORT1}}`), không phải port của container.
- Cilium dùng một Service LoadBalancer chung là `kube-system/cilium-ingress`. Lab không có cloud nên service này không có EXTERNAL-IP, test qua ClusterIP từ node.
- Host không khớp thì Ingress trả về 404.
