# Solution

```bash
kubectl get nodes                       # {{NODE}} NotReady
ssh {{NODE}}
sudo -i
systemctl status kubelet                # inactive? failed? disabled?
journalctl -u kubelet -n 50 --no-pager  # the real error message
```

<!-- FAULT=disabled -->
The kubelet service is **stopped and disabled**:
```bash
systemctl enable --now kubelet
```
<!-- /FAULT -->
<!-- FAULT=config-path -->
The log says `failed to load kubelet config file ... config.yml: no such file`. The systemd drop-in points to the wrong file:
```bash
systemctl cat kubelet                   # shows the drop-in path
vim /usr/lib/systemd/system/kubelet.service.d/10-kubeadm.conf   # --config=/var/lib/kubelet/config.yaml
systemctl daemon-reload && systemctl restart kubelet
```
<!-- /FAULT -->
<!-- FAULT=ca-path -->
The log says `unable to load client CA file /etc/kubernetes/pki/ca-bundle.crt`:
```bash
ls /etc/kubernetes/pki/                 # the real file is ca.crt
vim /var/lib/kubelet/config.yaml        # clientCAFile: /etc/kubernetes/pki/ca.crt
systemctl restart kubelet
```
<!-- /FAULT -->
<!-- FAULT=binary-path -->
The log or `systemctl status` says `/usr/local/bin/kubelet: No such file or directory`:
```bash
which kubelet                           # /usr/bin/kubelet
vim /usr/lib/systemd/system/kubelet.service.d/10-kubeadm.conf   # ExecStart=/usr/bin/kubelet ...
systemctl daemon-reload && systemctl restart kubelet
```
<!-- /FAULT -->

**Giải thích:** quy trình sửa kubelet trong kỳ thi luôn theo các bước sau:
1. `systemctl status kubelet`: xem service đang **inactive**, **failed** hay **disabled**.
2. `journalctl -u kubelet`: đọc thông báo lỗi thật, đừng đoán.
3. Sửa đúng file: `systemctl cat kubelet` cho thấy file unit và drop-in. `/var/lib/kubelet/config.yaml` là file KubeletConfiguration.
4. Sửa file unit thì phải `daemon-reload`. Phải `enable` thì kubelet mới tự chạy lại sau khi reboot.
