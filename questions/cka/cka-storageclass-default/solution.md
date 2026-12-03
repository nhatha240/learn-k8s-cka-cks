# Solution

```bash
kubectl get sc local-path -o jsonpath='{.provisioner}'      # rancher.io/local-path
cat <<'YAML' | kubectl apply -f -
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: {{SC}}
  annotations: {storageclass.kubernetes.io/is-default-class: "true"}
provisioner: rancher.io/local-path
reclaimPolicy: Retain
volumeBindingMode: WaitForFirstConsumer
YAML
kubectl annotate sc local-path storageclass.kubernetes.io/is-default-class=false --overwrite
kubectl get sc            # exactly one "(default)"
```
Then the PVC (no `storageClassName`) and the Pod that mounts it at `/data`.

**Giải thích:**
- StorageClass mặc định được đánh dấu bằng annotation `storageclass.kubernetes.io/is-default-class: "true"`. Nếu có **hai** class mặc định, Kubernetes chọn class được tạo gần nhất. Vì vậy hãy bỏ đánh dấu ở class cũ.
- `WaitForFirstConsumer`: PVC ở trạng thái `Pending` cho tới khi có pod dùng nó. Nhờ vậy volume được tạo đúng node mà pod chạy. Đây là trạng thái bình thường, không phải lỗi.
- `Retain`: xóa PVC thì PV và dữ liệu **vẫn giữ lại**, chuyển sang trạng thái `Released`.
- `reclaimPolicy` của StorageClass không đổi được sau khi tạo, phải xóa class rồi tạo lại.
- Class mặc định chỉ được gán **lúc tạo** PVC, và không bao giờ đổi lại sau đó. Nếu tạo PVC ngay sau khi đổi annotation, API server có thể vẫn dùng thông tin cũ trong cache và gán class cũ. Hãy kiểm tra `kubectl get pvc` (cột `STORAGECLASS`). Nếu sai thì xóa PVC rồi tạo lại.
