# Solution

```bash
kubectl -n {{NS}} exec deploy/{{APP}} -- grep Cap /proc/1/status      # CapEff: 00000000a80425fb (runtime default)
```
```yaml
# kubectl -n {{NS}} edit deploy {{APP}}
      containers:
      - name: web
        securityContext:
          allowPrivilegeEscalation: false
          capabilities:
            drop: ["ALL"]
            add: ["NET_BIND_SERVICE"]      # bind ports < 1024
```
```bash
kubectl -n {{NS}} exec deploy/{{APP}} -- grep -E 'CapEff|NoNewPrivs' /proc/1/status   # 0000000000000400, 1
# decode a mask on any Linux box with libcap: capsh --decode=0000000000000400  -> cap_net_bind_service
```

**Giải thích:**
- Ngay cả khi chạy bằng root, container chỉ có những capability còn lại sau `drop`. Bit 10 (`0x400`) là `CAP_NET_BIND_SERVICE`.
- Thứ tự không quan trọng: Kubernetes luôn `drop` trước rồi mới `add`.
- `allowPrivilegeEscalation: false` bật cờ `no_new_privs`: binary setuid không còn nâng quyền được nữa.
