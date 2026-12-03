# Solution

```bash
ssh {{NODE}}
sudo -i
mkdir -p $(dirname {{FILE}})
vim /etc/falco/falco.yaml
```
```yaml
json_output: true
priority: {{PRIO}}
file_output:
  enabled: true
  keep_alive: false
  filename: {{FILE}}
```
```bash
systemctl restart falco && systemctl status falco
# trigger from lab-main-cp:
kubectl run t --image=busybox --rm -it --restart=Never --overrides='{"spec":{"nodeName":"{{NODE}}"}}' -- cat /etc/shadow
tail -1 {{FILE}} | jq '{rule, priority, output_fields}'
```

**Giải thích:**
- `priority` là ngưỡng **tối thiểu**: rule có mức thấp hơn ngưỡng thì không phát cảnh báo. Thứ tự từ cao xuống: emergency, alert, critical, error, warning, notice, informational, debug.
- `json_output` áp dụng cho mọi kênh output (stdout, file, syslog...). JSON có `rule`, `priority`, `output_fields` nên dễ đẩy sang SIEM.
- Falco không tự tạo thư mục cho `filename`. Nếu thư mục chưa có, Falco không ghi được (xem `journalctl -u falco`).
