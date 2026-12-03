# shellcheck shell=bash
param NSW word
derive NS "gw-$NSW"
param GW pick public-gw edge-gw shared-gw
param ROUTE pick app-route shop-route canary-route
param HOSTW word
derive HOST "$HOSTW.example.lab"
param PFX pick /app /v1 /store /portal
param HDR pick x-canary x-env x-beta x-tier
param HVAL pick "true" canary beta gold
param PORT int 8100 8199
