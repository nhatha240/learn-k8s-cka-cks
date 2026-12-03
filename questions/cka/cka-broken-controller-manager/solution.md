# Solution

No ReplicaSet behind a Deployment means the **Deployment controller** is not running, so the problem is in kube-controller-manager:
```bash
kubectl -n kube-system get pods | grep controller-manager
ssh lab-main-cp; sudo -i
crictl ps -a | grep controller-manager
crictl logs <id>        # or: journalctl -u kubelet | grep controller-manager
vim /etc/kubernetes/manifests/kube-controller-manager.yaml
```
<!-- FAULT=kubeconfig -->
`stat /etc/kubernetes/controller-manager.config: no such file`. Fix `--kubeconfig=/etc/kubernetes/controller-manager.conf`.
<!-- /FAULT -->
<!-- FAULT=signing-cert -->
`open /etc/kubernetes/pki/ca-signing.crt: no such file or directory`. Fix `--cluster-signing-cert-file=/etc/kubernetes/pki/ca.crt` (`ls /etc/kubernetes/pki`).
<!-- /FAULT -->
<!-- FAULT=command -->
`exec: "kube-controller-manger": executable file not found`. The command has a typo. Fix it to `kube-controller-manager`.
<!-- /FAULT -->
<!-- FAULT=image -->
`ErrImagePull`: the tag `v…-rc.9` does not exist. Use the same tag as kube-apiserver and kube-scheduler.
<!-- /FAULT -->

**Giải thích:** phân biệt nhanh thành phần nào hỏng qua triệu chứng:

| Triệu chứng | Thành phần hỏng |
|---|---|
| Deployment không có ReplicaSet, ReplicaSet không tạo Pod, node chết không bị đánh dấu | controller-manager |
| Pod Pending không có event | scheduler |
| `kubectl` không kết nối được | apiserver |

Static pod được kubelet tạo lại ngay khi file manifest thay đổi.
