# shellcheck shell=bash
param NSW word
derive NS "batch-$NSW"
param APP pick indexer collector scheduler-agent
param DIR pick /var/cache/app /tmp/work /run/app
param RUNAS int 1000 1999
