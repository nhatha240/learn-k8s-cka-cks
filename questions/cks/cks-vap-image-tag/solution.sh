#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
if [[ $MODE == tag ]]; then
  expr="object.spec.template.spec.containers.all(c, c.image.contains('@') || (!c.image.endsWith(':latest') && c.image.substring(c.image.lastIndexOf('/') + 1).contains(':')))"
else
  expr="object.spec.template.spec.containers.all(c, c.image.contains('@sha256:'))"
fi
k apply -f - <<YAML
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicy
metadata: {name: $POL}
spec:
  failurePolicy: Fail
  matchConstraints:
    resourceRules:
    - {apiGroups: [apps], apiVersions: [v1], operations: [CREATE, UPDATE], resources: [deployments]}
  validations:
  - expression: "$expr"
    message: "$MSG"
---
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicyBinding
metadata: {name: $POL}
spec:
  policyName: $POL
  validationActions: [Deny]
  matchResources:
    namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: $NS}}
YAML
