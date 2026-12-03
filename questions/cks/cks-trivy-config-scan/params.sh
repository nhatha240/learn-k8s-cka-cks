# shellcheck shell=bash
param NSW word
derive NS "ledger-$NSW"
param APP pick ledger-api payout-worker fx-rates
param HOSTNS pick hostPID hostNetwork hostIPC
param SEVS pick HIGH,CRITICAL MEDIUM,HIGH,CRITICAL
derive DIR /opt/answers/cks-trivy-config-scan
