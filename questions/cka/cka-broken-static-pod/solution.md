# Solution

```bash
kubectl -n {{NS}} describe pod -l app={{APP}}     # no events at all = nobody is scheduling
kubectl -n kube-system get pods                   # kube-scheduler missing / CrashLoopBackOff / ImagePullBackOff
ssh lab-main-cp
sudo -i
crictl ps -a | grep scheduler                     # exited container?
crictl logs <container-id>                        # or: journalctl -u kubelet | grep scheduler
vim /etc/kubernetes/manifests/kube-scheduler.yaml
```

<!-- FAULT=image -->
The image tag does not exist (`ErrImagePull`). Change it back to `registry.k8s.io/kube-scheduler:v<cluster version>`, the same tag as the other control-plane images.
<!-- /FAULT -->
<!-- FAULT=kubeconfig -->
The log says `stat /etc/kubernetes/scheduler.config: no such file`. Fix the flag to `--kubeconfig=/etc/kubernetes/scheduler.conf`. Also check `--authentication-kubeconfig` and `--authorization-kubeconfig`.
<!-- /FAULT -->
<!-- FAULT=command -->
The container cannot start: `exec: "kube-schedular": executable file not found`. Fix the first `command` entry to `kube-scheduler`.
<!-- /FAULT -->
<!-- FAULT=config-flag -->
The log says `open /etc/kubernetes/scheduler-config.yaml: no such file or directory`. Someone added a `--config` flag that points to a file that does not exist. Remove the flag. If you really needed a config file, create a valid `KubeSchedulerConfiguration` and mount it into the pod with a hostPath volume.
<!-- /FAULT -->

The kubelet watches `/etc/kubernetes/manifests` and recreates the static pod by itself within ~20 s. No `kubectl apply` is needed.

**Giải thích:**
- Pod **Pending mà không có event nào** gần như chắc chắn là do scheduler không chạy. Nếu scheduler chạy mà không đặt được pod, sẽ có event `FailedScheduling`.
- Static pod do **kubelet** quản lý, không do API server quản lý. Vì vậy phải sửa file manifest trên node. `kubectl edit` mirror pod là vô ích.
- Đừng để file backup `.yaml` trong `/etc/kubernetes/manifests`: kubelet sẽ chạy cả file đó.
