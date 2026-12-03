# Solution

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: {{NP}}, namespace: {{NSDB}}}
spec:
  podSelector: {matchLabels: {app: db}}
  policyTypes: [Ingress]
  ingress:
  - from:
    - namespaceSelector: {matchLabels: {team: {{TEAM}}}}   # ONE list item ...
      podSelector: {matchLabels: {role: api}}            # ... with two selectors = AND
    ports: [{protocol: TCP, port: {{PORT}}}]
```

**Giải thích:** cái bẫy kinh điển nằm ở **dấu gạch đầu dòng**:
- `- namespaceSelector: ...` và `podSelector: ...` trong **cùng một** phần tử: điều kiện **AND**, tức pod `role=api` **trong** namespace `team={{TEAM}}`.
- `- namespaceSelector: ...` và `- podSelector: ...` thành **hai** phần tử: điều kiện **OR**. Khi đó mọi pod trong namespace kia, **hoặc** pod `role=api` cùng namespace với db, đều vào được. Sai yêu cầu.
- Kiểm tra lại bằng `kubectl describe networkpolicy {{NP}} -n {{NSDB}}`.
