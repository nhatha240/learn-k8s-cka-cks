# shellcheck shell=bash
param NSW word
derive NS "ship-$NSW"
param BASE pick alpine:3.20 debian:12-slim ubuntu:24.04
param SECRETENV pick AWS_SECRET_ACCESS_KEY DB_PASSWORD API_TOKEN
param RUNAS int 10000 20000
param APP pick invoice-api search-api notify-api
derive DIR /opt/answers/cks-static-analysis
