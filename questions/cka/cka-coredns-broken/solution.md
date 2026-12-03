# Solution

```bash
kubectl run t --rm -it --image=busybox --restart=Never -- nslookup {{SVC}}.{{NS}}   # fails
kubectl -n kube-system get deploy,pods -l k8s-app=kube-dns
kubectl -n kube-system get svc kube-dns -o wide; kubectl -n kube-system get endpointslices -l kubernetes.io/service-name=kube-dns
kubectl -n kube-system logs deploy/coredns
kubectl -n kube-system get cm coredns -o yaml
```
<!-- FAULT=scaled-zero -->
The CoreDNS Deployment has **0 replicas**: `kubectl -n kube-system scale deploy coredns --replicas=2`.
<!-- /FAULT -->
<!-- FAULT=svc-selector -->
The `kube-dns` Service selects `k8s-app=kube-dns-v2`, so it has **no endpoints**. Patch the selector back to `k8s-app: kube-dns`.
<!-- /FAULT -->
<!-- FAULT=corefile-zone -->
The Corefile serves zone `cluster.lab` instead of `cluster.local`. Fix `kubernetes cluster.local in-addr.arpa ip6.arpa`, then `kubectl -n kube-system rollout restart deploy coredns`.
<!-- /FAULT -->
<!-- FAULT=corefile-forward -->
CoreDNS crashes or times out: the Corefile has `endpoint https://10.255.255.2:6443` in the kubernetes plugin, and an unreachable `forward` upstream. Remove the `endpoint` line, set `forward . /etc/resolv.conf`, then restart CoreDNS.
<!-- /FAULT -->

**Giải thích:** debug DNS theo thứ tự từ dưới lên:
1. Pod CoreDNS có đang chạy không?
2. Service `kube-dns` có endpoint không? Selector có khớp label của pod không?
3. Corefile có đúng zone `cluster.local` và upstream không?
4. Có NetworkPolicy nào chặn port 53 không?

Gọi được bằng ClusterIP mà không gọi được bằng tên thì gần như chắc chắn là lỗi DNS, không phải lỗi Service.
