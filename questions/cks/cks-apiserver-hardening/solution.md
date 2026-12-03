# Solution

```bash
sudo cp /etc/kubernetes/manifests/kube-apiserver.yaml /root/kube-apiserver.yaml.bak   # backup OUTSIDE the manifests dir
sudo vim /etc/kubernetes/manifests/kube-apiserver.yaml
```
```yaml
    - --authorization-mode=Node,RBAC
    - --enable-admission-plugins=NodeRestriction
    - --profiling=false
```
<!-- FAULT=alwaysallow -->
It said `--authorization-mode=Node,RBAC,AlwaysAllow`. Authorizers are asked in order: when RBAC has no rule, it answers "no opinion",
so `AlwaysAllow` allowed **everything**, for every authenticated user.
<!-- /FAULT -->
<!-- FAULT=noderestriction -->
It said `--enable-admission-plugins=ServiceAccount`: without `NodeRestriction`, a stolen kubelet credential can relabel or taint
**any** node and attract sensitive pods.
<!-- /FAULT -->
<!-- FAULT=both -->
It said `--authorization-mode=Node,RBAC,AlwaysAllow` (when RBAC has no rule, `AlwaysAllow` allowed everything) and
`--enable-admission-plugins=ServiceAccount` (no `NodeRestriction`, so a kubelet could modify any node).
<!-- /FAULT -->

The kubelet recreates the static pod (1-2 minutes). Watch it:
```bash
watch "sudo crictl ps --name kube-apiserver"
sudo crictl logs $(sudo crictl ps -a --name kube-apiserver -q | head -1) 2>&1 | tail   # if it does not come back
kubectl get --raw /readyz
kubectl auth can-i get secrets -n kube-system --as=system:serviceaccount:default:default   # no
```

**Giải thích:**
- `AlwaysAllow` không bao giờ được xuất hiện trong `--authorization-mode`, kể cả ở cuối danh sách.
- NodeRestriction đi kèm Node authorizer: authorizer cho kubelet quyền "chạm vào nodes/pods", còn admission plugin giới hạn đúng **node của chính nó**.
- Nếu API server không lên: `crictl ps -a` và `crictl logs`, hoặc xem `/var/log/pods/kube-system_kube-apiserver-*`.
