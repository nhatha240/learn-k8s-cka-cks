Use context: `kubectl config use-context lab-main`

Falco runs as the systemd service `falco` on `{{NODE}}` (`ssh {{NODE}}`, `sudo -i`).

Add a custom rule to `/etc/falco/falco_rules.local.yaml` on `{{NODE}}`:
- rule name: `{{RULE}}`
- it fires when the process `{{TOOL}}` is **started inside a container**
- priority: `WARNING`
- output, exactly in this format:
  `{{PREFIX}} user=%user.name container=%container.id proc=%proc.name cmdline=%proc.cmdline`

Make sure Falco picks up the rule. Check with `journalctl -u falco -f` while you run `{{TOOL}}` in a pod on `{{NODE}}`.
