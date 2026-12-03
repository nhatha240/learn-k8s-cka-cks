#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
lab_ns "$NS"
sudo mkdir -p "$CHARTDIR" && sudo chown ubuntu:ubuntu "$CHARTDIR"
tmp=$(mktemp -d)
for v in 1.0.0 2.0.0; do
  rm -rf "${tmp:?}/webapp"; helm create "$tmp/webapp" >/dev/null
  sed -i -e "s/^version: .*/version: $v/" -e "s/^appVersion: .*/appVersion: \"${IMG_NGINX#*:}\"/" "$tmp/webapp/Chart.yaml"
  [[ $v == 2.0.0 ]] && sed -i 's/^description: .*/description: webapp v2 with pod labels/' "$tmp/webapp/Chart.yaml"
  helm package "$tmp/webapp" -d "$CHARTDIR" >/dev/null
done
rm -rf "${tmp:?}"
h uninstall "$REL" -n "$NS" >/dev/null 2>&1 || true
case $MODE in
  upgrade)  h install "$REL" "$CHARTDIR/webapp-1.0.0.tgz" -n "$NS" --set service.type=NodePort --wait --timeout 3m >/dev/null ;;
  rollback) h install "$REL" "$CHARTDIR/webapp-1.0.0.tgz" -n "$NS" --set service.type=NodePort --wait --timeout 3m >/dev/null
            h upgrade "$REL" "$CHARTDIR/webapp-2.0.0.tgz" -n "$NS" --reuse-values --set image.tag=9.99-does-not-exist >/dev/null ;;
esac
true
