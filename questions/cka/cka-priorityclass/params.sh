# shellcheck shell=bash
param NSW word
derive NS "prio-$NSW"
param PC pick business-critical tier-1 high-priority
param APP pick payments-core order-engine auth-service
param MODE pick below-system above-existing
