# Solution

```bash
sudo jq -c 'select(.verb=="delete" and .objectRef.resource=="secrets" and .objectRef.name=="{{SECRET}}")
            | {user: .user.username, code: .responseStatus.code, time: .requestReceivedTimestamp}' {{LOG}}
```
Several users tried, but only **one** request succeeded (`code` 200; 403 = forbidden). Also note that `{{SECRET}}-old` is a different secret.
```bash
echo <user> > {{OUT}}
kubectl -n {{NS}} get rolebindings -o wide          # the USERS column
kubectl -n {{NS}} delete rolebinding <binding of that user>
```

**Giải thích:**
- Mỗi dòng audit log là một object JSON, nên `jq` lọc được rất nhanh. `grep {{SECRET}}` cũng khớp `{{SECRET}}-old`, rất dễ nhầm.
- Trường cần đọc: `verb`, `objectRef` (cái gì), `user.username` (ai), `responseStatus.code` (có thành công không).
- Không có lệnh `kubectl` nào tìm binding theo user. Đọc cột `USERS` của `-o wide`, hoặc lọc `.subjects[]` bằng jq.
