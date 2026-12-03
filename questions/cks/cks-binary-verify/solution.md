# Solution

```bash
cd {{DIR}}
sha512sum -c release.sha512          # prints OK / FAILED for each file
sha512sum kubelet                    # or compare one by one by hand
rm <every file reported FAILED>
```

**Giải thích:** `sha512sum -c` đọc các dòng `<hash>  <tên-file>` và tự tính lại hash. Ngoài đời, hash chính thức lấy từ
`https://dl.k8s.io/release/v{{KVER}}/bin/linux/<arch>/<binary>.sha512`. Chỉ một byte khác cũng làm hash thay đổi hoàn toàn.
