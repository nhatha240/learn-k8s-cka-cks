# shellcheck shell=bash
param NSW word
derive NS "web-$NSW"
param HOSTW word
derive HOST "$HOSTW.lab.local"
param P sample 2 /shop /api /blog /admin /docs /status
derive P1 "${P%% *}"
derive P2 "${P##* }"
param S1 pick store cart checkout
param S2 pick content search profile
param PORT1 int 8080 8099
param PORT2 int 9000 9099
param ING pick main-ingress web-routing edge site-ingress
