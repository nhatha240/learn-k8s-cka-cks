# Solution

`kubectl` is useless while the API server is down, so work on the node:
```bash
ssh lab-upg-cp; sudo -i
crictl ps -a | grep kube-apiserver            # Exited, restarting
crictl logs <container-id> 2>&1 | tail -20    # the real error
ls /var/log/pods/kube-system_kube-apiserver-*/kube-apiserver/   # logs also land here
journalctl -u kubelet | grep apiserver | tail # if the container never starts
vim /etc/kubernetes/manifests/kube-apiserver.yaml
```
<!-- FAULT=etcd-port -->
Logs: `Error while dialing ... 127.0.0.1:2380 ... authentication handshake failed`. **2380 is the etcd peer port**. Clients use **2379**: `--etcd-servers=https://127.0.0.1:2379`.
<!-- /FAULT -->
<!-- FAULT=tls-cert -->
Logs: `open /etc/kubernetes/pki/api-server.crt: no such file or directory`. Fix `--tls-cert-file=/etc/kubernetes/pki/apiserver.crt`.
<!-- /FAULT -->
<!-- FAULT=admission-plugin -->
Logs: `enable-admission-plugins plugin "PodSecurityPolicy" is unknown`. PSP was removed in Kubernetes 1.25. Remove it from `--enable-admission-plugins` (Pod Security Admission replaces it).
<!-- /FAULT -->
<!-- FAULT=service-cidr -->
Logs: `invalid CIDR address: 10.96.0.0/33`. Restore `--service-cluster-ip-range=10.96.0.0/12`, the same range as `serviceSubnet` in `kubectl -n kube-system get cm kubeadm-config -o yaml`.
<!-- /FAULT -->

Wait 30-60 s after saving: the kubelet restarts the static pod. Then run `kubectl --context lab-upgrade get nodes`.

**Giải thích:**
- Khi API server chết, công cụ của bạn là `crictl ps -a` và `crictl logs` trên node, và log trong `/var/log/pods/`. `kubectl logs` không dùng được.
- Nhớ các port của etcd: **2379** cho client, **2380** cho peer.
- Mẹo: nếu kubelet báo lỗi parse YAML thì container không được tạo luôn. Lúc đó xem `journalctl -u kubelet`.
