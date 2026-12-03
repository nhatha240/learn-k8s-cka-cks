# Solution

```bash
# 1. CRDs of one group
kubectl get crd -o custom-columns=NAME:.metadata.name,GROUP:.spec.group --no-headers \
  | awk '$2=="{{GROUPQ}}" {print $1}' | sort > {{OUT}}
# 2. learn the CRD
kubectl get crd backuppolicies.ops.lab.io -o yaml | less     # versions: v1 is the storage version
kubectl explain backuppolicy.spec --api-version=ops.lab.io/v1
cat <<'YAML' | kubectl apply -f -
apiVersion: ops.lab.io/v1
kind: BackupPolicy
metadata: {name: {{CRNAME}}, namespace: {{NS}}}
spec:
  schedule: "{{SCHEDULE}}"
  retentionDays: {{RETENTION}}
  target: etcd
YAML
```

**Giải thích:**
- Tên của một CRD luôn có dạng `<plural>.<group>`. Đừng lọc theo đuôi tên bằng `grep`: một nhóm như `cilium.io` sẽ khớp nhầm với cả `*.cilium.io`. Hãy lọc chính xác trên trường `.spec.group`.
- `kubectl explain` cũng hoạt động với CRD có schema. Đây là cách nhanh nhất để biết tên trường, ví dụ `retentionDays` chứ không phải `retention`.
- Trường bắt buộc (`required`) và `enum` được API server kiểm tra ngay khi tạo resource.
