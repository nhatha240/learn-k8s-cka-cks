# Solution

<!-- MODE=restarts -->
```bash
kubectl -n {{NS}} get pods --sort-by='.status.containerStatuses[0].restartCount'
kubectl -n {{NS}} get pods --sort-by='.status.containerStatuses[0].restartCount' -o name | tail -1 | cut -d/ -f2 > {{OUT}}
```
<!-- /MODE -->
<!-- MODE=logline -->
```bash
for p in $(kubectl -n {{NS}} get pods -o name); do kubectl -n {{NS}} logs $p | grep -q "{{ERR}}" && echo ${p#pod/}; done > {{OUT}}
```
<!-- /MODE -->
<!-- MODE=label -->
```bash
kubectl -n {{NS}} get pods -l team={{TEAM}} -o custom-columns=:metadata.name --no-headers | sort > {{OUT}}
```
<!-- /MODE -->
```bash
cat {{OUT}}
```

**Giải thích:**
- Kỳ thi rất hay yêu cầu "ghi kết quả vào file". Hãy ghi **đúng định dạng** đề yêu cầu: chỉ tên pod, không có tiền tố `pod/`, không kèm header.
- Các công cụ hay dùng: `--sort-by`, `-o custom-columns=...`, `--no-headers`, `-o jsonpath`, `-l` (lọc theo label).
