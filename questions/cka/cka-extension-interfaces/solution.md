# Solution

```bash
ssh {{NODE}} sudo grep containerRuntimeEndpoint /var/lib/kubelet/config.yaml     # CRI
kubectl get node {{NODE}} -o wide                                               # CONTAINER-RUNTIME column
ssh {{NODE}} ls /etc/cni/net.d/                                                 # CNI (first file in sort order wins)
kubectl get sc                                                                  # "(default)" + PROVISIONER
```

**Giải thích:** Kubernetes cắm các thành phần ngoài vào qua 3 interface chuẩn:
- **CRI** (Container Runtime Interface): kubelet ↔ containerd/CRI-O qua một unix socket. Endpoint nằm trong `config.yaml` của kubelet.
- **CNI** (Container Network Interface): file cấu hình trong `/etc/cni/net.d/` và binary trong `/opt/cni/bin/`. Kubelet dùng file **đầu tiên theo thứ tự chữ cái**.
- **CSI** (Container Storage Interface): driver lưu trữ, được tham chiếu qua `provisioner` của StorageClass. `kubectl get csidrivers` liệt kê các driver CSI.
