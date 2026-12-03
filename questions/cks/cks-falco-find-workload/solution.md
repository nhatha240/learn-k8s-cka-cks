# Solution

```bash
ssh lab-main-w1     # then lab-main-w2
sudo journalctl -u falco --no-pager | grep -i 'sensitive file'
# ... Warning Sensitive file opened for reading by non-trusted program (file={{FILE}} ... container_id=3f2a... ...)
sudo crictl ps --id 3f2a                    # container name + POD ID
sudo crictl inspect 3f2a | jq '.status.labels'   # io.kubernetes.pod.name / namespace
exit
kubectl -n {{NS}} get pod <pod> -o jsonpath='{.metadata.ownerReferences[0].name}'   # the ReplicaSet <deploy>-<hash>
echo <deployment> > {{OUT}}
kubectl -n {{NS}} scale deploy <deployment> --replicas=0
```

**Giải thích:**
- Rule mặc định `Read sensitive file untrusted` báo khi một chương trình "không tin cậy" mở `/etc/shadow`, `/etc/sudoers`, `/etc/pam.conf`, ...
- Cảnh báo cho biết `container_id` (12 ký tự đầu). `crictl` chuyển nó thành pod, và `ownerReferences` của pod chỉ ra ReplicaSet/Deployment.
- Scale về 0 (thay vì xoá) giữ lại Deployment để điều tra tiếp, mà không còn container nào chạy.
