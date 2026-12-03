#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
KEY=$(head -c 32 /dev/urandom | base64)
on_node lab-main-cp "mkdir -p $ENCDIR && cat >$ENC <<YAML
apiVersion: apiserver.config.k8s.io/v1
kind: EncryptionConfiguration
resources:
  - resources: [secrets]
    providers:
      - $MODE:
          keys:
            - name: $KEYNAME
              secret: $KEY
      - identity: {}
YAML
chmod 600 $ENC
grep -q -- '--encryption-provider-config' $MANIFEST || sed -i '/- --authorization-mode=/a\    - --encryption-provider-config=$ENC' $MANIFEST
grep -q 'name: enc$' $MANIFEST || {
  sed -i '/^    volumeMounts:$/a\    - mountPath: $ENCDIR\n      name: enc\n      readOnly: true' $MANIFEST
  sed -i '/^  volumes:$/a\  - hostPath:\n      path: $ENCDIR\n      type: DirectoryOrCreate\n    name: enc' $MANIFEST
}"
api_up() { [[ $(k get --raw /readyz --request-timeout=5s 2>/dev/null) == ok ]] && grep -q -- '--encryption-provider-config' <<<"$(pgrep -af '^kube-apiserver ')"; }
eventually 300 api_up
sleep 10
k get secrets -n "$NS" -o json | k replace -f - >/dev/null
