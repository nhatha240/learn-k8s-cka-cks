# Solution

```bash
kubectl -n {{NS}} autoscale deploy {{APP}} --min={{MIN}} --max={{MAX}} --cpu-percent={{CPU}} --dry-run=client -o yaml > hpa.yaml
# add:
#   behavior:
#     scaleDown:
#       stabilizationWindowSeconds: {{STAB}}
kubectl apply -f hpa.yaml
kubectl -n {{NS}} get hpa {{APP}}        # TARGETS shows cpu: <unknown>/{{CPU}}% ?
kubectl -n {{NS}} describe hpa {{APP}}   # "missing request for cpu"
kubectl -n {{NS}} set resources deploy {{APP}} --requests=cpu=50m
```

**Giải thích:**
- **Utilization** được tính bằng `mức CPU đang dùng ÷ CPU request`. Container **không có `requests.cpu`** thì HPA không tính được, và hiện `<unknown>`. Đây là cái bẫy chính của câu này.
- HPA cần **metrics-server**. Kiểm tra bằng `kubectl top pods`.
- `behavior.scaleDown.stabilizationWindowSeconds` chống dao động: HPA chọn số replica cao nhất được đề xuất trong khoảng thời gian đó rồi mới giảm.
