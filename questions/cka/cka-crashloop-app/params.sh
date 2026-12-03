# shellcheck shell=bash
param NSW word
derive NS "app-$NSW"
param APP pick frontend gateway portal checkout
param CM pick app-settings runtime-config web-env
param MODE pick production staging canary
param FAULT pick cm-key command liveness-port
