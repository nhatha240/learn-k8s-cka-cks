# Solution

```bash
kubectl -n {{NS}} get deploy -o custom-columns=NAME:.metadata.name,IMAGE:.spec.template.spec.containers[0].image
for i in $(kubectl -n {{NS}} get deploy -o jsonpath='{.items[*].spec.template.spec.containers[0].image}'); do
  echo "== $i"; trivy image -q --severity {{SEV}} "$i" | grep -E 'Total|^│ [a-z]' | head -5
done
kubectl -n {{NS}} delete deploy <each deployment whose image has {{SEV}} findings>
```

**Giải thích:**
- `--severity {{SEV}}` chỉ báo đúng mức này. Dòng `Total: N` cho biết số lỗ hổng. `-q` tắt log tiến trình.
- `busybox` không có cơ sở dữ liệu gói (không apk/dpkg), nên Trivy không có gì để đối chiếu và trả 0. "0 lỗ hổng" không có nghĩa là an toàn tuyệt đối.
- Trivy tải DB lỗ hổng mới mỗi ngày, nên kết quả có thể đổi theo thời gian. Trong lab, DB đã tải sẵn và dùng chung cho cả bạn lẫn script chấm.
