# shellcheck shell=bash
param NSW word
derive NS "bank-$NSW"
param WEB pick web ui frontend
param DB pick ledger accounts store
param PORT int 5400 5499
param NP pick allow-web-to-db web-db-access db-ingress-web
