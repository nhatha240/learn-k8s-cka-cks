# shellcheck shell=bash
param NSW word
derive NS "rel-$NSW"
param APP pick storefront landing api-docs
param SURGE pick 1 2 25%
param UNAVAIL pick 0 1
param REV pick 2 3
# images per revision: 1 = pinned nginx, 2 and 3 = older tags, 4 = broken
derive IMG_REV2 "nginx:1.31-alpine"
derive IMG_REV3 "nginx:1.30-alpine"
