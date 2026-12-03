# Solution

```bash
kubectl -n {{NS}} describe pod -l app={{APP}} | sed -n '/Events/,$p'   # FailedScheduling message
```
<!-- FAULT=requests -->
`0/3 nodes are available: 3 Insufficient cpu`. The container requests **64 CPUs**. Lower the CPU request (e.g. `100m`) and keep memory `{{MEM}}`:
```bash
kubectl -n {{NS}} set resources deploy {{APP}} --requests=cpu=100m,memory={{MEM}}
```
<!-- /FAULT -->
<!-- FAULT=node-selector -->
`node(s) didn't match Pod's node affinity/selector`. No node has the label `disktype=nvme-ultra` (`kubectl get nodes --show-labels`). Remove the `nodeSelector` from the Deployment (or label a node, if the task allows that).
<!-- /FAULT -->
<!-- FAULT=pvc-class -->
`pod has unbound immediate PersistentVolumeClaims`. `kubectl -n {{NS}} get pvc` shows `Pending`, because StorageClass `fast-ssd` does not exist (`kubectl get sc`).
`storageClassName` of a PVC is immutable. Scale the Deployment to 0 (the PVC is protected while a Pod uses it), delete the PVC, recreate it with `storageClassName: local-path` (or leave it empty to use the default class), then scale back to 1.
<!-- /FAULT -->

**Giải thích:**
- Pod Pending thì luôn xem **Events / FailedScheduling** trước. Scheduler ghi rõ lý do loại từng node: thiếu tài nguyên, không khớp selector/affinity, có taint, hoặc PVC chưa bind.
- Request là lượng tài nguyên được **đặt trước**. Request lớn hơn allocatable của mọi node thì pod không bao giờ được đặt.
