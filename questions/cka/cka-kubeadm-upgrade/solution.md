# Solution

**Control plane** (`ssh lab-upg-cp`, `sudo -i`):
```bash
# 1. point apt at the new minor version
sed -i 's/v{{FROM}}/v{{TO_MINOR}}/; s#v1\.[0-9]*/deb#v{{TO_MINOR}}/deb#' /etc/apt/sources.list.d/kubernetes.list
curl -fsSL https://pkgs.k8s.io/core:/stable:/v{{TO_MINOR}}/deb/Release.key | gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
apt-get update && apt-cache madison kubeadm | grep {{TO}}
# 2. kubeadm first
apt-mark unhold kubeadm && apt-get install -y kubeadm={{TO}}-* && apt-mark hold kubeadm
kubeadm upgrade plan
kubeadm upgrade apply v{{TO}}
# 3. drain, kubelet + kubectl, uncordon
kubectl drain lab-upg-cp --ignore-daemonsets --delete-emptydir-data     # (from a machine with kubectl)
apt-mark unhold kubelet kubectl && apt-get install -y kubelet={{TO}}-* kubectl={{TO}}-* && apt-mark hold kubelet kubectl
systemctl daemon-reload && systemctl restart kubelet
kubectl uncordon lab-upg-cp
```
**Worker** (`ssh lab-upg-w1`, `sudo -i`): same apt repo change, then
```bash
apt-mark unhold kubeadm && apt-get install -y kubeadm={{TO}}-* && apt-mark hold kubeadm
kubeadm upgrade node                      # NOT "upgrade apply" on workers
kubectl drain lab-upg-w1 --ignore-daemonsets --delete-emptydir-data   # from lab-main-cp: --context lab-upgrade
apt-mark unhold kubelet kubectl && apt-get install -y kubelet={{TO}}-* kubectl={{TO}}-* && apt-mark hold kubelet kubectl
systemctl daemon-reload && systemctl restart kubelet
kubectl uncordon lab-upg-w1
```

**Giải thích:**
- Thứ tự bắt buộc: control plane trước, worker sau. Trên mỗi node: **kubeadm → upgrade apply/node → drain → kubelet/kubectl → restart → uncordon**.
- Mỗi lần chỉ được nâng **một minor version**.
- Repo `pkgs.k8s.io` tách riêng theo minor version. Không đổi repo thì `apt` không thấy bản mới, đây là lỗi hay gặp nhất.
- `kubeadm upgrade apply` chỉ chạy trên control plane đầu tiên. Worker dùng `kubeadm upgrade node`.
- Tài liệu chính thức nằm ở kubernetes.io → *Upgrading kubeadm clusters*, được phép mở trong lúc thi.
