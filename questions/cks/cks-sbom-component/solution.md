# Solution

```bash
IMG=$(kubectl -n {{NS}} get deploy {{TARGET}} -o jsonpath='{.spec.template.spec.containers[0].image}')
trivy image --format {{FORMAT}} --output {{SBOM}} $IMG

for d in frontend fetcher legacy; do
  i=$(kubectl -n {{NS}} get deploy $d -o jsonpath='{.spec.template.spec.containers[0].image}')
  echo "== $d ($i)"
  trivy image -q --format cyclonedx $i | jq -r '.components[].name' | grep -x {{PKG}}
done
echo <deployment> > {{OUT}}
kubectl -n {{NS}} delete deploy <deployment>
```
(`trivy image --list-all-pkgs --format table` also prints every package.)

**Giải thích:**
- SBOM là danh sách mọi thành phần (gói OS, thư viện ngôn ngữ) có trong image. Khi có lỗ hổng mới, chỉ cần tìm trong SBOM đã lưu là biết image nào bị ảnh hưởng, không phải quét lại từ đầu.
- SPDX và CycloneDX là hai chuẩn SBOM phổ biến. `trivy image --format spdx-json|cyclonedx` sinh ra cả hai. Ngoài đời thường dùng thêm `bom`, `syft`.
- Một gói có trong image **chưa chắc** có lỗ hổng đang bị khai thác. SBOM trả lời câu hỏi "có gì trong image", còn scanner trả lời "cái nào có lỗ hổng".
