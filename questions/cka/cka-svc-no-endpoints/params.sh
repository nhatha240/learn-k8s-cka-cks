# shellcheck shell=bash
param NSW word
derive NS "svc-$NSW"
param APP pick catalog pricing reviews search
param PORT int 8300 8399
param FAULT pick selector target-port named-port
