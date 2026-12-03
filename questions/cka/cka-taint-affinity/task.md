Use context: `kubectl config use-context lab-main`

Node `{{NODE}}` is tainted `{{TKEY}}={{TVAL}}:{{EFFECT}}` and labelled `{{LKEY}}={{LVAL}}`.

Create a Pod `{{POD}}` in namespace `{{NS}}` (image `nginx`) that:
- tolerates this taint, and
- uses **required node affinity** on the label `{{LKEY}}={{LVAL}}`, so it can only run on `{{NODE}}`.

Do not use `nodeName` or `nodeSelector`, and do not remove the taint.
