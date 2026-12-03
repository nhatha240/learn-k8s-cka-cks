# Solution

```yaml
apiVersion: v1
kind: Service
metadata: {name: {{SVC}}, namespace: {{NS}}}
spec: {clusterIP: None, selector: {app: {{STS}}}, ports: [{port: 80}]}
---
apiVersion: apps/v1
kind: StatefulSet
metadata: {name: {{STS}}, namespace: {{NS}}}
spec:
  serviceName: {{SVC}}
  replicas: 2
  selector: {matchLabels: {app: {{STS}}}}
  template:
    metadata: {labels: {app: {{STS}}}}
    spec:
      containers:
      - name: nginx
        image: nginx
        volumeMounts: [{name: data, mountPath: {{MOUNT}}}]
  volumeClaimTemplates:
  - metadata: {name: data}
    spec:
      accessModes: [ReadWriteOnce]
      storageClassName: local-path
      resources: {requests: {storage: {{SIZE}}}}
```

**Giải thích:**
- `volumeClaimTemplates` tạo **một PVC riêng cho mỗi pod**, tên là `<template>-<sts>-<ordinal>`. Ở đây tên template là `data`, nên PVC là `data-{{STS}}-0` và `data-{{STS}}-1`.
- Pod `{{STS}}-0` bị xóa sẽ được tạo lại **cùng tên** và gắn lại **cùng PVC**.
- Xóa StatefulSet **không** xóa PVC (mặc định là Retain).
- Headless Service (`clusterIP: None`) cho mỗi pod một tên DNS ổn định: `{{STS}}-0.{{SVC}}.{{NS}}.svc.cluster.local`.
