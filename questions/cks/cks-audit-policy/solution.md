# Solution

```yaml
# sudo mkdir -p {{POLDIR}} {{LOGDIR}}; sudo vim {{POLICY}}
apiVersion: audit.k8s.io/v1
kind: Policy
omitStages: [RequestReceived]
rules:                                  # FIRST matching rule wins
- level: Metadata
  resources:
  - group: ""
    resources: [secrets]
- level: RequestResponse
  namespaces: [{{NS}}]
  resources:
  - group: ""                           # "apps" for deployments
    resources: [{{RES}}]
- level: None
```
`/etc/kubernetes/manifests/kube-apiserver.yaml`:
```yaml
    - --audit-policy-file={{POLICY}}
    - --audit-log-path={{LOG}}
    - --audit-log-maxage={{MAXAGE}}
    - --audit-log-maxbackup={{MAXBACKUP}}
...
    volumeMounts:
    - {mountPath: {{POLDIR}}, name: audit-policy, readOnly: true}
    - {mountPath: {{LOGDIR}}, name: audit-log}
...
  volumes:
  - {hostPath: {path: {{POLDIR}}, type: DirectoryOrCreate}, name: audit-policy}
  - {hostPath: {path: {{LOGDIR}}, type: DirectoryOrCreate}, name: audit-log}
```
```bash
kubectl -n {{NS}} create configmap t --from-literal=a=b          # or your {{RES}}
sudo tail -f {{LOG}} | jq -c '{level, verb, objectRef}'
```

**Giải thích:**
- Luật được xét **từ trên xuống**, luật khớp đầu tiên quyết định. `level: None` ở cuối là "mọi thứ còn lại thì không ghi".
- `Metadata` chỉ ghi ai làm gì với object nào, không ghi nội dung. Với Secret đây là bắt buộc, vì `Request`/`RequestResponse` sẽ ghi giá trị secret vào log.
- `deployments` thuộc group `apps`, còn `configmaps` và `serviceaccounts` thuộc core group `""`. Sai group thì luật không bao giờ khớp.
- Policy và log nằm trên node, nhưng API server chạy trong pod, nên cần **hai** hostPath volume (policy chỉ đọc, log ghi được).
