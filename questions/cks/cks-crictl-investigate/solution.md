# Solution

```bash
ssh lab-main-w1
sudo -i
ps -eo pid,args | grep {{PROC}}                  # the process, if it runs on this node
crictl ps                                        # running containers
for c in $(crictl ps -q); do echo "== $c"; crictl exec $c ps -o args | grep {{PROC}}; done
crictl inspect <container-id> | jq '.status.labels'    # io.kubernetes.pod.name / .namespace
#  or from a PID:  crictl inspect --output go-template --template '{{.info.pid}}' <id>
exit; exit                                       # nothing? try lab-main-w2
echo <namespace>/<pod> > {{OUT}}
kubectl -n <namespace> delete pod <pod>
```

**Giải thích:**
- `crictl` nói chuyện thẳng với containerd trên node. Đây là cách điều tra khi bạn chỉ vào được node, hoặc khi không tin cái API server đang báo.
- Container do Kubernetes tạo có label `io.kubernetes.pod.name` và `io.kubernetes.pod.namespace`. Đó là cầu nối từ container ID về pod.
- `kubectl get pod -o yaml` không giúp được: payload được mã hoá base64 trong biến môi trường, chỉ lộ ra khi đã chạy.
