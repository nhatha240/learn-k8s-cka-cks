# Solution

```bash
ssh lab-main-cp   # you are already there
sudo kube-bench run --targets master | grep -E '^\[FAIL\] 1\.(3|4)'
#  1.3.2 Ensure that the --profiling argument is set to false            (controller-manager)
#  1.3.7 Ensure that the --bind-address argument is set to 127.0.0.1     (controller-manager)
#  1.4.1 Ensure that the --profiling argument is set to false            (scheduler)
#  1.4.2 Ensure that the --bind-address argument is set to 127.0.0.1     (scheduler)
sudo vim /etc/kubernetes/manifests/kube-scheduler.yaml
sudo vim /etc/kubernetes/manifests/kube-controller-manager.yaml
```
In the `command:` list of **both** manifests:
```yaml
    - --bind-address=127.0.0.1
    - --profiling=false
```
The kubelet restarts static pods by itself when the file changes (wait ~30-60s):
```bash
watch crictl ps                                   # new container IDs
kubectl -n kube-system get pod -l tier=control-plane
sudo ss -ltnp | grep -E '10257|10259'             # 127.0.0.1:10257 / 127.0.0.1:10259
```

**Giải thích:**
- `--profiling` mở `/debug/pprof`, lộ thông tin nội bộ và có thể bị dùng để làm chậm tiến trình. Mặc định là `true` khi không có cờ.
- `--bind-address=0.0.0.0` mở cổng metrics/healthz cho cả mạng. Control plane chỉ cần nghe ở loopback.
- Đừng để file backup `.yaml` **trong** `/etc/kubernetes/manifests/`: kubelet sẽ chạy cả file đó như một static pod thứ hai.
