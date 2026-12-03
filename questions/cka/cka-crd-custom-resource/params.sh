# shellcheck shell=bash
param NSW word
derive NS "ops-$NSW"
param CRNAME pick nightly hourly weekly-db
param SCHEDULE pick "0 2 * * *" "*/30 * * * *" "15 3 * * 0"
param RETENTION int 3 14
param GROUPQ pick gateway.networking.k8s.io cilium.io
derive OUT "/opt/answers/cka-crd-custom-resource/crds.txt"
