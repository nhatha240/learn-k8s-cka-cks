#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
on_node lab-main-cp "mkdir -p $POLDIR $LOGDIR && cat >$POLICY <<YAML
apiVersion: audit.k8s.io/v1
kind: Policy
omitStages: [RequestReceived]
rules:
- level: Metadata
  resources: [{group: '', resources: [secrets]}]
- level: RequestResponse
  namespaces: [$NS]
  resources: [{group: '$( [[ $RES == deployments ]] && echo apps )', resources: [$RES]}]
- level: None
YAML
grep -q -- '--audit-policy-file' $MANIFEST || sed -i '/- --authorization-mode=/a\    - --audit-policy-file=$POLICY\n    - --audit-log-path=$LOG\n    - --audit-log-maxage=$MAXAGE\n    - --audit-log-maxbackup=$MAXBACKUP' $MANIFEST
grep -q 'name: audit-policy$' $MANIFEST || {
  sed -i '/^    volumeMounts:$/a\    - mountPath: $POLDIR\n      name: audit-policy\n      readOnly: true\n    - mountPath: $LOGDIR\n      name: audit-log' $MANIFEST
  sed -i '/^  volumes:$/a\  - hostPath:\n      path: $POLDIR\n      type: DirectoryOrCreate\n    name: audit-policy\n  - hostPath:\n      path: $LOGDIR\n      type: DirectoryOrCreate\n    name: audit-log' $MANIFEST
}"
api_up() { [[ $(k get --raw /readyz --request-timeout=5s 2>/dev/null) == ok ]] && grep -q -- '--audit-policy-file' <<<"$(pgrep -af '^kube-apiserver ')"; }
eventually 300 api_up
