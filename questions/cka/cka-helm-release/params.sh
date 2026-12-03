# shellcheck shell=bash
param NSW word
derive NS "helm-$NSW"
param REL pick web-portal shopfront docs-site status-page
param MODE pick install upgrade rollback
param REPLICAS int 2 4
derive CHARTDIR /opt/charts
