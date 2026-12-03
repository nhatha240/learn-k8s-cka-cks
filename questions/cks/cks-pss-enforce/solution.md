# Solution

```bash
kubectl label ns {{NS}} pod-security.kubernetes.io/enforce={{LEVEL}} pod-security.kubernetes.io/enforce-version=latest
# Warning: existing pods in namespace "{{NS}}" violate the new PodSecurity enforce level ...
kubectl -n {{NS}} rollout restart deploy {{APP}}
kubectl -n {{NS}} get rs        # the new ReplicaSet cannot create pods:
kubectl -n {{NS}} describe rs <new-rs> | grep -A3 forbidden    # lists exactly what is wrong
kubectl -n {{NS}} edit deploy {{APP}}
```
<!-- LEVEL=baseline -->
Baseline forbids host namespaces and privileged containers. Remove them:
```yaml
    spec:
      hostPID: false                 # or delete the line
      containers:
      - name: app
        securityContext:
          privileged: false          # or delete the line
```
<!-- /LEVEL -->
<!-- LEVEL=restricted -->
Restricted requires all of this:
```yaml
    spec:
      securityContext:
        runAsNonRoot: true
        runAsUser: 65532             # any non-zero UID; needed if the image does not set a USER
        seccompProfile: {type: RuntimeDefault}
      containers:
      - name: app
        securityContext:
          allowPrivilegeEscalation: false
          capabilities: {drop: ["ALL"]}
```
<!-- /LEVEL -->
```bash
kubectl label ns {{NS}} pod-security.kubernetes.io/enforce={{LEVEL}} --overwrite --dry-run=server   # no warning = compliant
```

**Giải thích:**
- Pod Security admission chỉ kiểm tra **pod mới**. Pod đang chạy không bị đuổi, nên phải cho Deployment tạo lại pod.
- Bị từ chối là **pod**, không phải Deployment. Lỗi nằm trong events của ReplicaSet (`kubectl describe rs`).
- Mẹo: chạy lại `kubectl label --dry-run=server` với cùng mức. Nó liệt kê mọi pod đang vi phạm.
