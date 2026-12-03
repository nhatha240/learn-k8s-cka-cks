# Solution

```bash
kubectl -n {{NS}} get pod -l app={{APP}} -o jsonpath='{.items[0].status.containerStatuses[0].imageID}'
# docker.io/library/nginx@sha256:3c4c...
kubectl -n {{NS}} set image deploy/{{APP}} nginx=nginx@sha256:3c4c...
kubectl -n {{NS}} rollout status deploy {{APP}}
```

**Giải thích:**
- `imageID` trong status của pod là digest của image **thực sự đang chạy**, do container runtime báo về.
- Digest là hash nội dung: nếu nội dung image đổi thì digest đổi theo, nên không ai đánh tráo được image sau một digest. Tag (`:1.31`) thì có thể bị đẩy đè.
- Image multi-arch có một digest cho "index" và một digest cho từng kiến trúc. Dùng digest của index là an toàn trên mọi node.
