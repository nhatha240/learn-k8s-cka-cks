# shellcheck shell=bash
param USERN pick alice bob carol dave erin
param GROUP pick developers qa-team auditors
param NSW word
derive NS "dev-$NSW"
param RES pick pods deployments services
derive CERTDIR /opt/certs
