# Solution

```bash
mkdir -p {{BASEDIR}}/overlays/prod
cat > {{BASEDIR}}/overlays/prod/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: {{NS}}
namePrefix: prod-
resources:
- ../../base
labels:
- pairs: {env: {{ENVL}}}
replicas:
- name: {{APP}}          # the name in the BASE, before the prefix
  count: {{REPLICAS}}
configMapGenerator:
- name: app-config
  behavior: replace      # the base already generates app-config
  literals: [LOG_LEVEL={{LEVEL}}]
YAML
kubectl kustomize {{BASEDIR}}/overlays/prod      # preview
kubectl create ns {{NS}}
kubectl apply -k {{BASEDIR}}/overlays/prod
```

**Giải thích:**
- **Overlay** là bản tùy biến chồng lên **base** theo từng môi trường. Base giữ nguyên, không sửa.
- `configMapGenerator` gắn thêm hậu tố hash vào tên ConfigMap, ví dụ `prod-app-config-7h2k9`. Kustomize tự sửa mọi chỗ tham chiếu tới nó, nên khi config đổi thì Deployment cũng tự rollout lại.
- Base đã sinh sẵn `app-config`, nên overlay phải dùng `behavior: replace` (hoặc `merge`). Không có dòng này, kustomize báo lỗi trùng tên.
- `labels.pairs` chỉ gắn label vào metadata. `commonLabels` (đã deprecated) gắn cả vào selector.
