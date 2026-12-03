# Solution

```bash
kubectl -n {{NS}} rollout history deploy {{APP}}
kubectl -n {{NS}} rollout history deploy {{APP}} --revision={{REV}}      # shows the image
kubectl -n {{NS}} rollout history deploy {{APP}} --revision={{REV}} | awk '/Image:/ {print $2}' > /opt/answers/cka-rollout-rollback/image.txt
kubectl -n {{NS}} rollout undo deploy {{APP}} --to-revision={{REV}}
kubectl -n {{NS}} patch deploy {{APP}} -p '{"spec":{"strategy":{"rollingUpdate":{"maxSurge":{{SURGE}},"maxUnavailable":{{UNAVAIL}}}}}}'
#   (percentages must be quoted strings: "25%")
kubectl -n {{NS}} rollout status deploy {{APP}}
```

**Giải thích:**
- Mỗi lần **pod template** thay đổi, Deployment tạo một **ReplicaSet mới**, tức một revision mới. Đổi số replica hay strategy thì không tạo revision.
- `rollout undo --to-revision=N` sao chép template của revision N thành một **revision mới**. Revision N cũ biến mất khỏi danh sách history.
- Ý nghĩa của `maxSurge` và `maxUnavailable`:
  - `maxSurge`: số pod được tạo **vượt** số replica trong lúc update.
  - `maxUnavailable`: số pod được phép **không sẵn sàng**.
  - Đặt `maxUnavailable: 0` thì luôn giữ đủ số pod phục vụ.
