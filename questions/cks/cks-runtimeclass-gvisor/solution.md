# Solution

```yaml
apiVersion: node.k8s.io/v1
kind: RuntimeClass
metadata: {name: {{RC}}}
handler: runsc            # the runtime name in containerd's config (runtimes.runsc)
```
```bash
kubectl -n {{NS}} patch deploy {{APP}} -p '{"spec":{"template":{"spec":{"runtimeClassName":"{{RC}}"}}}}'
kubectl -n {{NS}} rollout status deploy {{APP}}
kubectl -n {{NS}} exec deploy/{{APP}} -- dmesg     # "Starting gVisor..."
kubectl -n {{NS}} exec deploy/{{APP}} -- uname -r  # the gVisor kernel version, not the node's
```

**Giải thích:**
- RuntimeClass là object cấp cluster (không có namespace). `handler` phải khớp đúng tên runtime trong `/etc/containerd/config.toml`
  (`[plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.runsc]`).
- gVisor chặn syscall của ứng dụng bằng một "kernel" chạy ở user space. Container không gọi thẳng vào kernel của node, nên một lỗ hổng kernel khó bị khai thác hơn.
- Pod kẹt `ContainerCreating` với lỗi "no runtime for runsc" nghĩa là node đó chưa cài gVisor. Lúc đó dùng `scheduling.nodeSelector` trong RuntimeClass để chỉ đặt pod lên node có gVisor.
