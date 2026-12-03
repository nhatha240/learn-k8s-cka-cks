# Solution

```bash
head -c 32 /dev/urandom | base64          # the key
sudo mkdir -p {{ENCDIR}}
sudo vim {{ENC}}
```
```yaml
apiVersion: apiserver.config.k8s.io/v1
kind: EncryptionConfiguration
resources:
  - resources: [secrets]
    providers:
      - {{MODE}}:                  # FIRST provider = used to WRITE
          keys:
            - name: {{KEYNAME}}
              secret: <base64 of 32 random bytes>
      - identity: {}             # LAST = can still READ old, unencrypted data
```
`/etc/kubernetes/manifests/kube-apiserver.yaml`: the flag, plus a volume so the file exists **inside** the pod:
```yaml
    - --encryption-provider-config={{ENC}}
...
    volumeMounts:
    - {mountPath: {{ENCDIR}}, name: enc, readOnly: true}
...
  volumes:
  - {hostPath: {path: {{ENCDIR}}, type: DirectoryOrCreate}, name: enc}
```
```bash
watch "sudo crictl ps --name kube-apiserver"     # wait for the restart
kubectl -n {{NS}} get secrets -o json | kubectl replace -f -     # rewrite = re-encrypt existing secrets
sudo ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key \
  get /registry/secrets/{{NS}}/{{SEC}} | hexdump -C | head      # k8s:enc:{{MODE}}:v1:{{KEYNAME}}:...
```

**Giải thích:**
- Provider **đầu tiên** dùng để ghi. Khi đọc, API server thử lần lượt mọi provider. Nếu đặt `identity` lên đầu thì dữ liệu mới vẫn ghi dạng rõ.
- Bật mã hoá chỉ áp dụng cho lần ghi **tiếp theo**. Secret cũ phải được ghi lại (`get ... | replace`) mới được mã hoá.
- Quên volume/volumeMount thì API server không tìm thấy file và không khởi động. Xem lỗi bằng `crictl ps -a` rồi `crictl logs`.
- Đừng làm mất key: không có key thì không đọc lại được Secret đã mã hoá.
