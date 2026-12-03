# Solution

`kubectl expose` cannot set a fixed nodePort, so generate the YAML and edit it:
```bash
kubectl -n {{NS}} expose deploy {{APP}} --name={{SVC}} --type=NodePort --port={{PORT}} --target-port=web --dry-run=client -o yaml > svc.yaml
# add under ports[0]:   nodePort: {{NODEPORT}}
kubectl apply -f svc.yaml
curl http://$(kubectl get node lab-main-w1 -o jsonpath='{.status.addresses[0].address}'):{{NODEPORT}}
```

**Giải thích:**
- Có 3 loại port, rất dễ nhầm:
  - `port`: port của Service (ClusterIP).
  - `targetPort`: port của container. Có thể ghi **tên** port.
  - `nodePort`: port mở trên **mọi node**, mặc định trong khoảng 30000–32767.
- Dùng tên cho `targetPort` có lợi: khi container đổi số port thì Service vẫn đúng.
