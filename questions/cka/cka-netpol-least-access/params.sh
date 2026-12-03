# shellcheck shell=bash
param NSW word
derive NS "shop-$NSW"
param MODE pick ingress egress
param PORT int 8000 8999
param CLIENT pick frontend web portal storefront
param API pick api orders catalog billing
param NP pick restrict-api lock-down only-frontend allow-narrow
derive DECOY "metrics"
