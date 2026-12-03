# Solution

```bash
ssh {{NODE}}
sudo -i
cat {{SRC}}                       # the profile NAME is after the keyword "profile": {{PROFILE}}
apparmor_parser -q {{SRC}}        # load (enforce is the default); -r to replace
aa-status | grep {{PROFILE}}      # listed under "profiles are in enforce mode"
exit
```
```yaml
apiVersion: v1
kind: Pod
metadata: {name: {{POD}}, namespace: {{NS}}}
spec:
  nodeName: {{NODE}}              # or a nodeSelector: the profile only exists on this node
  containers:
  - name: main
    image: {{IMG_BUSYBOX}}
    command: ["sleep", "3600"]
    securityContext:
      appArmorProfile:
        type: Localhost
        localhostProfile: {{PROFILE}}
```
```bash
kubectl -n {{NS}} exec {{POD}} -- cat /proc/1/attr/current     # {{PROFILE}} (enforce)
<!-- MODE=write -->
kubectl -n {{NS}} exec {{POD}} -- touch /tmp/x                  # Permission denied
<!-- /MODE -->
<!-- MODE=network -->
kubectl -n {{NS}} exec {{POD}} -- wget -T2 kubernetes.default   # socket: Permission denied
<!-- /MODE -->
```

**Giải thích:**
- `localhostProfile` là **tên profile** khai báo trong file (sau từ khoá `profile`), không phải đường dẫn file.
- Profile phải được nạp trên **node chạy pod**. Nếu chưa nạp, pod kẹt ở trạng thái lỗi `CreateContainerError`, kèm thông báo "apparmor profile not found".
- Profile nạp bằng `apparmor_parser` sẽ mất khi reboot. Muốn giữ lâu dài thì đặt file vào `/etc/apparmor.d/`.
