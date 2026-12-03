# Solution

```bash
kubectl get pv {{PV}} -o yaml | grep -A5 claimRef      # still points to {{NSOLD}}/old-claim (with its uid)
kubectl patch pv {{PV}} --type=json -p '[{"op":"remove","path":"/spec/claimRef"}]'
kubectl get pv {{PV}}                                   # STATUS: Available
```
```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: {{PVC}}, namespace: {{NSNEW}}}
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: archive
  volumeName: {{PV}}            # pin to this PV
  resources: {requests: {storage: 1Gi}}
---
apiVersion: v1
kind: Pod
metadata: {name: reader, namespace: {{NSNEW}}}
spec:
  containers: [{name: c, image: busybox, command: [sleep, "3600"], volumeMounts: [{name: a, mountPath: /archive}]}]
  volumes: [{name: a, persistentVolumeClaim: {claimName: {{PVC}}}}]
```

**Giải thích:**
- PV có `Retain` khi mất PVC sẽ chuyển sang `Released`. Nó vẫn giữ `claimRef` trỏ tới PVC cũ (kèm uid), nên **không PVC mới nào bind được**.
- Gỡ `spec.claimRef` (hoặc chỉ gỡ `claimRef.uid`) để đưa PV về `Available`. Dữ liệu vẫn còn nguyên.
- PV dạng `local` có `nodeAffinity`, nên pod tự được xếp lên đúng node chứa dữ liệu.
