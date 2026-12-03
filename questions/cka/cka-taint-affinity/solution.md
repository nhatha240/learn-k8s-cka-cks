# Solution

```yaml
apiVersion: v1
kind: Pod
metadata: {name: {{POD}}, namespace: {{NS}}}
spec:
  tolerations:
  - {key: {{TKEY}}, operator: Equal, value: {{TVAL}}, effect: {{EFFECT}}}
  affinity:
    nodeAffinity:
      requiredDuringSchedulingIgnoredDuringExecution:
        nodeSelectorTerms:
        - matchExpressions:
          - {key: {{LKEY}}, operator: In, values: [{{LVAL}}]}
  containers:
  - {name: nginx, image: nginx}
```

**Giải thích:**
- **Taint/Toleration** và **Affinity** giải quyết hai việc khác nhau:
  - Toleration chỉ *cho phép* pod chạy trên node bị taint, không *bắt buộc* pod chạy ở đó.
  - Node affinity mới *kéo* pod về đúng node.
  - Muốn "chỉ chạy trên node X" thì cần cả hai.
- `effect` trong toleration phải khớp với taint, hoặc bỏ trống để khớp mọi effect.
- Với `NoExecute`, pod không có toleration đang chạy trên node sẽ bị evict ngay.
- `kubectl explain pod.spec.affinity.nodeAffinity --recursive` giúp nhớ cấu trúc YAML trong lúc thi.
