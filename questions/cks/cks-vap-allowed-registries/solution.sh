#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
k apply -f - <<YAML
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicy
metadata: {name: $POL}
spec:
  failurePolicy: Fail
  matchConstraints:
    resourceRules:
    - apiGroups: [""]
      apiVersions: ["v1"]
      operations: [CREATE, UPDATE]
      resources: [pods]
  validations:
  - expression: >-
      object.spec.containers.all(c, c.image.startsWith('$ALLOWED')) &&
      (!has(object.spec.initContainers) || object.spec.initContainers.all(c, c.image.startsWith('$ALLOWED')))
    message: "images must come from $ALLOWED"
---
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicyBinding
metadata: {name: $POL}
spec:
  policyName: $POL
  validationActions: [Deny]
  matchResources:
    namespaceSelector: {matchLabels: {image-policy: enforced}}
YAML
k label ns "$NS" "$LABEL" --overwrite
