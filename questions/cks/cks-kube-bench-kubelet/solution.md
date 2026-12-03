# Solution

```bash
ssh {{NODE}}
sudo -i
kube-bench run --targets node | grep -E '^\[FAIL\]'   # 4.2.x: anonymous-auth, authorization-mode, read-only-port
systemctl cat kubelet | grep -- --config            # the config file: /var/lib/kubelet/config.yaml
vim /var/lib/kubelet/config.yaml
```

The relevant part of `/var/lib/kubelet/config.yaml` must look like this:
```yaml
authentication:
  anonymous:
    enabled: false        # 401 for requests without credentials
  webhook:
    enabled: true
  x509:
    clientCAFile: /etc/kubernetes/pki/ca.crt
authorization:
  mode: Webhook           # ask the API server (SubjectAccessReview), never AlwaysAllow
readOnlyPort: 0           # or delete the line: 0 is the default
```
```bash
systemctl restart kubelet
systemctl status kubelet
kube-bench run --targets node --check 4.2.1,4.2.2,4.2.4   # IDs can differ between CIS versions
```

<!-- FAULT=anonymous -->
Here `authentication.anonymous.enabled` was `true`: anyone who can reach port 10250 was treated as `system:anonymous`.
<!-- /FAULT -->
<!-- FAULT=alwaysallow -->
Here `authorization.mode` was `AlwaysAllow`: every authenticated client (any ServiceAccount token) could exec into pods on this node.
<!-- /FAULT -->
<!-- FAULT=readonly -->
Here `readOnlyPort: 10255` was set: an unauthenticated HTTP port that leaks pod specs (env vars, images, ...).
<!-- /FAULT -->

**Giải thích:** kubelet có API riêng (cổng 10250) cho phép exec, đọc log và liệt kê pod. Ba thiết lập trên là các mục CIS 4.2.x. Kiểm tra từ máy khác:
`curl -sk https://{{NODE}}:10250/pods` phải trả 401, và `curl http://{{NODE}}:10255/pods` phải bị từ chối kết nối.
