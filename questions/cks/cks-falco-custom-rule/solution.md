# Solution

```bash
ssh {{NODE}}
sudo -i
vim /etc/falco/falco_rules.local.yaml
```
```yaml
- rule: {{RULE}}
  desc: {{TOOL}} started inside a container
  condition: spawned_process and container and proc.name = "{{TOOL}}"
  output: "{{PREFIX}} user=%user.name container=%container.id proc=%proc.name cmdline=%proc.cmdline"
  priority: WARNING
```
```bash
falco --dry-run -r /etc/falco/falco_rules.yaml -r /etc/falco/falco_rules.local.yaml   # syntax check (or: falco -V)
systemctl restart falco            # Falco also reloads by itself when the file changes
journalctl -u falco -f
# from lab-main-cp:
kubectl run t --image=busybox --rm -it --restart=Never --overrides='{"spec":{"nodeName":"{{NODE}}"}}' -- {{TOOL}} ...
```

**Giải thích:**
- `spawned_process` là macro có sẵn (`evt.type in (execve, execveat) and evt.dir=<`), tức là "một tiến trình vừa được khởi động".
  `container` là macro "không chạy trên host".
- Thứ tự nạp file: `falco_rules.yaml` trước, `falco_rules.local.yaml` sau. Rule riêng để ở file local thì không bị ghi đè khi nâng cấp Falco.
- Không cần thêm `%evt.time`/priority vào output: Falco tự in thời gian và mức độ ở đầu mỗi dòng.
