# shellcheck shell=bash
param NSW word
derive NS "prod-$NSW"
param POL pick allowed-registries trusted-images registry-allowlist
param ALLOWED pick registry.k8s.io/ ghcr.io/acme/ harbor.lab.internal/
derive LABEL "image-policy=enforced"
