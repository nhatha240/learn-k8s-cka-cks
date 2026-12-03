# Solution

```bash
kubectl -n kube-system edit cm coredns
```
<!-- MODE=hosts -->
Add a `hosts` block inside the `.:53 { ... }` server block:
```
.:53 {
    hosts {
       {{HOSTIP}} {{HOSTNAME_FQ}}
       fallthrough
    }
    errors
    ...
```
<!-- /MODE -->
<!-- MODE=rewrite -->
Add a `rewrite` rule inside the `.:53 { ... }` server block:
```
.:53 {
    rewrite name exact {{ALIAS}} backend.{{NS}}.svc.cluster.local
    errors
    ...
```
<!-- /MODE -->
```bash
kubectl -n kube-system rollout restart deploy coredns     # or wait ~1-2 min for the "reload" plugin
kubectl run t --rm -it --image=busybox --restart=Never -- nslookup <name>
```

**Giải thích:**
- Corefile gồm các **server block** dạng `zone:port { plugin... }`. Plugin chạy theo thứ tự định sẵn khi CoreDNS được build, không theo thứ tự viết trong file.
- `hosts` giống `/etc/hosts`. Bắt buộc có `fallthrough`: nếu thiếu, mọi tên không có trong danh sách sẽ bị trả lỗi NXDOMAIN ngay tại plugin `hosts`.
- `rewrite name` đổi tên truy vấn **trước** khi plugin `kubernetes` trả lời. Nhờ đó một tên tùy ý trỏ được tới tên Service thật.
- Sửa ConfigMap xong thì chờ plugin `reload` (~30-60 s) hoặc restart CoreDNS.
