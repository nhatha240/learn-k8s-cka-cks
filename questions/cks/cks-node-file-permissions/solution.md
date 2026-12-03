# Solution

```bash
ssh {{NODE}}
sudo -i
kube-bench run --targets node | grep -E '^\[FAIL\] 4\.1'
stat -c '%a %U:%G %n' /var/lib/kubelet/config.yaml /etc/kubernetes/kubelet.conf /etc/kubernetes/pki/ca.crt
chmod 600 /var/lib/kubelet/config.yaml /etc/kubernetes/kubelet.conf /etc/kubernetes/pki/ca.crt
chown root:root /var/lib/kubelet/config.yaml /etc/kubernetes/kubelet.conf /etc/kubernetes/pki/ca.crt
kube-bench run --targets node --check 4.1.5,4.1.6,4.1.7,4.1.8,4.1.9,4.1.10
```

**Giải thích:**
- `kubelet.conf` chứa chứng chỉ client của kubelet. Ai đọc được file này thì mạo danh được node.
- `config.yaml` quyết định cách kubelet xác thực (anonymous, authorization mode). Ai ghi được file này thì tắt được bảo vệ.
- "600 hoặc chặt hơn" nghĩa là nhóm và người khác không có quyền gì (`chmod go-rwx`). `400` cũng đạt.
