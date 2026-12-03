# Solution

```bash
kubectl --context lab-upgrade -n kube-system get pods -o wide | grep calico
kubectl --context lab-upgrade describe pod <stuck-pod>          # FailedCreatePodSandBox message
ssh {{NODE}}; sudo -i
ls /etc/cni/net.d/ /opt/cni/bin/
journalctl -u kubelet | grep -i cni | tail
```
<!-- FAULT=cni-config -->
Events: `no networks found in /etc/cni/net.d` / `network plugin is not ready: cni config uninitialized`. The Calico CNI config was removed. calico-node's `install-cni` init container writes it, so recreate the calico-node Pod on that node:
```bash
kubectl --context lab-upgrade -n kube-system delete pod -l k8s-app=calico-node --field-selector spec.nodeName={{NODE}}
```
<!-- /FAULT -->
<!-- FAULT=cni-binary -->
Events: `failed to find plugin "calico" in path [/opt/cni/bin]`. The binary is gone. Recreate the calico-node Pod on that node, and its `install-cni` init container copies the binaries back:
```bash
kubectl --context lab-upgrade -n kube-system delete pod -l k8s-app=calico-node --field-selector spec.nodeName={{NODE}}
```
<!-- /FAULT -->
<!-- FAULT=calico-image -->
calico-node on {{NODE}} is `ImagePullBackOff`: the DaemonSet image tag `v0.0.0-lab` does not exist. Set it back to the version of the other Calico images (`kubectl -n kube-system get ds calico-node -o yaml | grep image:` shows the init containers' tag). The DaemonSet uses `updateStrategy: OnDelete`, so after fixing the image, **delete the broken Pod** to recreate it:
```bash
kubectl --context lab-upgrade -n kube-system set image ds/calico-node calico-node=<registry>/calico/node:<same tag as the init containers>
kubectl --context lab-upgrade -n kube-system delete pod -l k8s-app=calico-node --field-selector spec.nodeName={{NODE}}
```
<!-- /FAULT -->
Then:
```bash
kubectl --context lab-upgrade run {{POD}} --image=busybox --overrides='{"spec":{"nodeName":"{{NODE}}"}}' -- sleep 3600
kubectl --context lab-upgrade get pod {{POD}} -o wide
```

**Giải thích:** CNI gồm 3 phần trên mỗi node:
1. **File cấu hình** trong `/etc/cni/net.d/`. Kubelet đọc file đầu tiên theo thứ tự chữ cái.
2. **Binary plugin** trong `/opt/cni/bin/`.
3. **Agent** (calico-node) giữ route và chính sách mạng.

Pod kẹt `ContainerCreating` kèm `FailedCreatePodSandBox` gần như luôn là lỗi CNI. Ở bước 2 dùng `nodeName` là hợp lệ, vì đề bài yêu cầu chỉ định node cho pod test.
