# Solution

```bash
ssh {{NODE}}
sudo mkdir -p /var/lib/kubelet/seccomp/profiles
sudo cp {{SRC}} /var/lib/kubelet/seccomp/profiles/{{PROFILE}}
exit
```
```yaml
apiVersion: v1
kind: Pod
metadata: {name: {{POD}}, namespace: {{NS}}}
spec:
  nodeName: {{NODE}}
  securityContext:
    seccompProfile:
      type: Localhost
      localhostProfile: profiles/{{PROFILE}}    # relative to /var/lib/kubelet/seccomp
  containers:
  - {name: main, image: {{IMG_BUSYBOX}}, command: ["sleep", "3600"]}
```
```bash
kubectl -n {{NS}} edit deploy {{DEP}}      # spec.template.spec.securityContext.seccompProfile.type: RuntimeDefault
kubectl -n {{NS}} exec {{POD}} -- grep Seccomp /proc/1/status     # Seccomp: 2 (filter)
```

**Giải thích:**
- `localhostProfile` là đường dẫn **tương đối** so với `/var/lib/kubelet/seccomp/` trên node. File phải có trên node chạy pod.
- `RuntimeDefault` là profile mặc định của containerd: chặn khoảng 50 syscall nguy hiểm (mount, kexec, ptrace, ...).
  `Unconfined` thì không lọc gì.
- `Seccomp: 0` là không lọc, `2` là đang có filter.
