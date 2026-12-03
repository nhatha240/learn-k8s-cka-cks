#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
answer_dir >/dev/null; rm -f "${OUT:?}"
k apply -f - >/dev/null <<'YAML'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata: {name: backuppolicies.ops.lab.io}
spec:
  group: ops.lab.io
  scope: Namespaced
  names: {plural: backuppolicies, singular: backuppolicy, kind: BackupPolicy, shortNames: [bp]}
  versions:
  - name: v1alpha1
    served: true
    storage: false
    schema: {openAPIV3Schema: {type: object, x-kubernetes-preserve-unknown-fields: true}}
  - name: v1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            required: [schedule, retentionDays, target]
            properties:
              schedule: {type: string}
              retentionDays: {type: integer, minimum: 1}
              target: {type: string, enum: [etcd, volumes, all]}
YAML
k wait --for=condition=Established crd/backuppolicies.ops.lab.io --timeout=30s >/dev/null
