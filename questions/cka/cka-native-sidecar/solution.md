# Solution

```bash
kubectl -n {{NS}} edit deploy {{APP}}
```
Add under `spec.template.spec`:
```yaml
initContainers:
- name: {{SIDE}}
  image: busybox
  restartPolicy: Always          # <- this makes it a native sidecar
  command: ["sh", "-c", "tail -F {{LOGDIR}}/{{LOGFILE}}"]
  volumeMounts:
  - {name: logs, mountPath: {{LOGDIR}}}
```
```bash
kubectl -n {{NS}} rollout status deploy {{APP}}
kubectl -n {{NS}} logs deploy/{{APP}} -c {{SIDE}}
```

**Giải thích:**
- Native sidecar là một **initContainer có `restartPolicy: Always`**. Nó khởi động trước container chính, chạy suốt vòng đời Pod và dừng sau container chính. Tính năng này GA từ Kubernetes 1.33.
- Thêm vào `containers` thường thì cũng chạy được, nhưng **không** phải native sidecar. Cách đó cũng không đảm bảo thứ tự khởi động và tắt, ví dụ với Job thì Pod không bao giờ hoàn thành.
- Hai container chia sẻ dữ liệu qua cùng volume `emptyDir`.
