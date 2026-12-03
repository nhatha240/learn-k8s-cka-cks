# shellcheck shell=bash
param DIRW word
derive DIR "/opt/candidates/$DIRW"
param BAD sample 2 kubeadm kubectl kubelet
param MODE pick one two
derive KVER "$K8S_VERSION"
