# shellcheck shell=bash
param SC pick retained-local keep-disk local-retain
param NSW word
derive NS "store-$NSW"
param PVC pick app-data reports-data uploads
param SIZE pick 1Gi 2Gi 3Gi
