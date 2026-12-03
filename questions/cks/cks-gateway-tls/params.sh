# shellcheck shell=bash
param NSW word
derive NS "edge-$NSW"
param APP pick shop blog docs status
derive HOST "$APP.$NSW.lab.internal"
param GW pick public-gw edge-gw web-gw
derive ROUTE "$APP-route"
derive SECRET "$APP-tls"
derive CERTDIR /opt/answers/cks-gateway-tls
