# shellcheck shell=bash
param NSW word
derive NS "secure-$NSW"
derive NS2 "public-$NSW"
param DENY pick default-deny deny-all zero-trust lockdown
param ALLOW pick allow-frontend frontend-to-api permit-web
param FRONT pick frontend web portal ui
param API pick api payments ledger accounts
param PORT int 8000 8999
