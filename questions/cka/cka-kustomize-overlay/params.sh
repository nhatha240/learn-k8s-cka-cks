# shellcheck shell=bash
param APP pick billing api-gateway search reports
param NSW word
derive NS "prod-$NSW"
param REPLICAS int 2 4
param LEVEL pick warn error info
param ENVL pick prod production live
derive BASEDIR "/opt/kustomize/$APP"
