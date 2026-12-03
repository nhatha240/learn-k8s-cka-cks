# Solution

```bash
ssh {{NODE}}
sudo -i
ss -ltnp | grep {{PORT}}                 # users:(("python3",pid=1234,...))
systemctl status 1234                    # systemd tells which unit owns a PID
#   or: cat /proc/1234/cgroup            -> .../system.slice/{{SVC}}.service
systemctl cat {{SVC}}.service            # ExecStart={{BIN}}
systemctl disable --now {{SVC}}.service  # stop + no start at boot
rm {{BIN}}
ss -ltn | grep {{PORT}}                  # nothing
exit; exit
echo {{SVC}}.service > {{OUT}}
```

**Giải thích:**
- `ss -ltnp` chỉ ra tiến trình đang nghe ở cổng nào. `systemctl status <PID>` cho biết tiến trình đó thuộc unit nào.
- `stop` chỉ dừng lần này. `disable` mới ngăn khởi động lại khi boot. `disable --now` làm cả hai.
- Có `Restart=always` thì `kill` tiến trình là vô ích, systemd sẽ chạy lại nó ngay.
- Muốn chắc chắn hơn: `systemctl mask` (trỏ unit tới /dev/null), rồi gỡ gói phần mềm (`apt purge`) nếu nó đến từ một gói.
