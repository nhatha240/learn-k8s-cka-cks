# Solution

```bash
kubectl describe node {{NODE}}        # Conditions: "container runtime is down" / "Kubelet stopped posting node status"
ssh {{NODE}}; sudo -i
systemctl status kubelet containerd
journalctl -u kubelet -n 40 --no-pager
```
<!-- FAULT=containerd-stopped -->
The log says `connect: no such file or directory ... containerd.sock`, and `systemctl status containerd` shows **inactive/disabled**:
```bash
systemctl enable --now containerd
systemctl restart kubelet
```
<!-- /FAULT -->
<!-- FAULT=runtime-endpoint -->
containerd is running, but the kubelet looks for `/run/containerd/containerd-v2.sock`:
```bash
grep containerRuntimeEndpoint /var/lib/kubelet/config.yaml
sed -i 's#containerd-v2.sock#containerd.sock#' /var/lib/kubelet/config.yaml
systemctl restart kubelet
```
<!-- /FAULT -->
<!-- FAULT=kubelet-server-port -->
The kubelet runs but logs `dial tcp <cp-ip>:6444: connect: connection refused`. The API server listens on **6443**:
```bash
grep server /etc/kubernetes/kubelet.conf
sed -i 's#:6444#:6443#' /etc/kubernetes/kubelet.conf
systemctl restart kubelet
```
<!-- /FAULT -->

**Giải thích:** node `NotReady` thường do một trong ba tầng hỏng:
1. **Runtime:** containerd chết, hoặc kubelet trỏ sai socket. Kiểm tra bằng `crictl info`.
2. **Kubelet:** service hoặc config hỏng.
3. **Kết nối tới API server:** kubeconfig `/etc/kubernetes/kubelet.conf` sai địa chỉ, hoặc cert hết hạn.

Đọc `journalctl -u kubelet` sẽ thấy ngay lỗi thuộc tầng nào. Nhớ `enable` service để nó tự chạy lại sau khi reboot.
