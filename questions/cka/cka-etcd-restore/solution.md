# Solution

```bash
ssh lab-upg-cp; sudo -i
etcdutl snapshot restore {{SNAP}} --data-dir {{DATADIR}}
vim /etc/kubernetes/manifests/etcd.yaml
#   volumes:
#   - hostPath: {path: {{DATADIR}}, type: DirectoryOrCreate}   # was /var/lib/etcd
#     name: etcd-data
# (leave --data-dir=/var/lib/etcd and the volumeMount unchanged: they are paths INSIDE the container)
watch crictl ps            # etcd and kube-apiserver restart, 1-2 minutes
kubectl --context lab-upgrade -n default get cm
```

**Giải thích:**
- `snapshot restore` tạo một **data dir mới**. Không ghi đè lên thư mục etcd đang chạy.
- Chỉ cần đổi `hostPath` của volume `etcd-data` sang thư mục mới. Kubelet thấy manifest đổi sẽ tự tạo lại pod etcd.
- Nếu đổi cả `--data-dir` thì phải đổi cả `mountPath` cho khớp. Cách gọn nhất là chỉ đổi `hostPath`.
- Sau khi restore, API server có thể mất 1-2 phút mới ổn định lại. Nên chờ, đừng sửa thêm gì.
