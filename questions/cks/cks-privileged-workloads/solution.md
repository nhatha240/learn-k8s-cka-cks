# Solution

```bash
kubectl -n {{NS}} get deploy -o custom-columns='NAME:.metadata.name,PRIV:.spec.template.spec.containers[*].securityContext.privileged,PID:.spec.template.spec.hostPID,IPC:.spec.template.spec.hostIPC,NET:.spec.template.spec.hostNetwork'
# or with jq:
kubectl -n {{NS}} get deploy -o json | jq -r '.items[]
  | select(.spec.template.spec as $s | ($s.hostPID // false) or ($s.hostIPC // false) or ($s.hostNetwork // false)
           or any($s.containers[]; .securityContext.privileged // false))
  | .metadata.name' | sort > {{OUT}}
for d in $(cat {{OUT}}); do kubectl -n {{NS}} scale deploy $d --replicas=0; done
```

**Giải thích:**
- `privileged: true`: container có mọi capability và thấy mọi thiết bị của node, gần như là root trên node.
- `hostPID`: thấy (và có thể ptrace/kill) mọi tiến trình của node. `hostNetwork`: dùng chung mạng của node, vượt qua NetworkPolicy.
  `hostIPC`: đọc được shared memory của tiến trình khác trên node.
- Cột `<none>` trong custom-columns nghĩa là trường không được đặt, tức là `false`.
