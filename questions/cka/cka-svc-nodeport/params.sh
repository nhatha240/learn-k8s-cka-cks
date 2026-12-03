# shellcheck shell=bash
param NSW word
derive NS "edge-$NSW"
param APP pick status-api health-board metrics-ui
param SVC pick public-web external-api partner-gw
param NODEPORT int 30100 30999
param PORT int 8000 8099
