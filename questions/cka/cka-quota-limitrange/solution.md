# Solution

```bash
kubectl -n {{NS}} create quota tenant-quota --hard=pods={{PODS}},requests.cpu={{REQCPU}},requests.memory={{REQMEM}}
cat <<'YAML' | kubectl -n {{NS}} apply -f -
apiVersion: v1
kind: LimitRange
metadata: {name: tenant-limits}
spec:
  limits:
  - type: Container
    defaultRequest: {cpu: {{DEFCPU}}, memory: {{DEFMEM}}}
    default:        {cpu: 500m, memory: {{MAXMEM}}}
    max:            {memory: {{MAXMEM}}}
YAML
kubectl -n {{NS}} run quota-test --image=nginx
kubectl -n {{NS}} get pod quota-test -o jsonpath='{.spec.containers[0].resources}'
kubectl -n {{NS}} describe quota tenant-quota
```

**Giải thích:**
- Khi namespace có ResourceQuota cho `requests.cpu`/`requests.memory`, **mọi pod mới bắt buộc phải khai báo request**. Nếu không có LimitRange cung cấp giá trị mặc định, pod `quota-test` sẽ bị từ chối với lỗi `must specify requests.cpu`.
- LimitRange chỉ áp vào pod **tạo sau** nó, ngay ở bước admission, và có thể chặn pod vượt `max`.
- Phân biệt: `default` là limit mặc định, `defaultRequest` là request mặc định.
