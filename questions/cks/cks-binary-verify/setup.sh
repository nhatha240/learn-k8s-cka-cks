#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
sudo rm -rf "${DIR:?}"; sudo mkdir -p "$DIR"
for b in kubeadm kubectl kubelet; do sudo cp /usr/bin/$b "$DIR/$b"; done
( cd "$DIR" && sha512sum kubeadm kubectl kubelet ) | sudo tee "$DIR/release.sha512" >/dev/null
read -r b1 b2 <<<"$BAD"
tamper() { printf '\x00lab-%s' "$LAB_SEED" | sudo tee -a "$DIR/$1" >/dev/null; }
tamper "$b1"; [[ $MODE == two ]] && tamper "$b2"
sudo chown -R ubuntu:ubuntu "$DIR"
