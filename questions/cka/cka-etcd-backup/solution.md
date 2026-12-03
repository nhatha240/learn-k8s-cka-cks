# Solution

```bash
ssh lab-main-cp; sudo -i
# the flags can be copied from the etcd static pod manifest:
grep -E 'cert|key|listen-client' /etc/kubernetes/manifests/etcd.yaml
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save {{SNAP}}
etcdutl snapshot status {{SNAP}} -w table
```

**Giải thích:**
- `etcdctl` cần đủ ba file: **CA** (`--cacert`), **cert** và **key** của client. Tất cả lấy từ `/etc/kubernetes/pki/etcd/`. Muốn biết đường dẫn chính xác thì xem manifest `etcd.yaml`.
- Từ etcd 3.5 trở đi, `snapshot status` và `snapshot restore` chuyển sang `etcdutl`. `etcdctl snapshot save` vẫn dùng bình thường.
- Snapshot được lấy trực tiếp từ etcd đang chạy, không cần dừng gì.
