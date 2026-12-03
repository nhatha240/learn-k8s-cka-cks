# Solution

```bash
cat <<YAML | kubectl apply -f -
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata: {name: {{USERN}}}
spec:
  request: $(base64 -w0 < {{CERTDIR}}/{{USERN}}.csr)
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 86400
  usages: [client auth]
YAML
kubectl certificate approve {{USERN}}
kubectl get csr {{USERN}} -o jsonpath='{.status.certificate}' | base64 -d > {{CERTDIR}}/{{USERN}}.crt
kubectl -n {{NS}} create role {{USERN}}-reader --verb=get,list,watch --resource={{RES}}
kubectl -n {{NS}} create rolebinding {{USERN}}-reader --role={{USERN}}-reader --user={{USERN}}
# test with the real credentials
kubectl config set-credentials {{USERN}} --client-certificate={{CERTDIR}}/{{USERN}}.crt --client-key={{CERTDIR}}/{{USERN}}.key --embed-certs
kubectl --user={{USERN}} -n {{NS}} get {{RES}}
```

**Giải thích:**
- Với cert client, Kubernetes lấy **CN làm tên user** và **O làm group**. Không có "đối tượng User" nào trong API cả.
- `signerName: kubernetes.io/kube-apiserver-client` và usage `client auth` là bắt buộc để cert dùng được với API server.
- `request` phải là CSR dạng PEM được mã hóa **base64 trên một dòng** (`base64 -w0`).
- Sau khi approve, cert nằm ở `.status.certificate`, cũng dạng base64.
