# Solution

```bash
kubectl -n {{NS}} create secret tls {{SECRET}} --cert={{CERTDIR}}/{{HOSTW}}.crt --key={{CERTDIR}}/{{HOSTW}}.key
kubectl -n {{NS}} create ingress {{APP}} --class=cilium --rule="{{HOST}}/*={{APP}}:80,tls={{SECRET}}"
# test
IP=$(kubectl -n kube-system get svc cilium-ingress -o jsonpath='{.spec.clusterIP}')
curl --cacert {{CERTDIR}}/{{HOSTW}}.crt --resolve {{HOST}}:443:$IP https://{{HOST}}/
```

**Giải thích:**
- Secret TLS có kiểu `kubernetes.io/tls` và đúng hai key `tls.crt`, `tls.key`. `kubectl create secret tls` tạo đúng định dạng này.
- Trong Ingress, `spec.tls[].hosts` phải khớp với host trong rule, và Secret phải **cùng namespace** với Ingress.
- Controller chọn cert theo **SNI**. Khi test bằng IP, dùng `--resolve` (hoặc `-servername` với openssl) để gửi đúng hostname.
