# shellcheck shell=bash
param W word
derive NSGW "infra-$W"
derive NSAPP "team-$W"
derive NSBACK "backend-$W"
param ROUTE pick orders-route api-route shop-route
param HOSTW word
derive HOST "$HOSTW.apps.lab"
param PORT int 8400 8499
param LKEY pick gateway-access shared-gw routes
