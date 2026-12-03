# shellcheck shell=bash
param NODE pick lab-main-w1 lab-main-w2
param NSW word
derive NS "maint-$NSW"
param APP pick cache-tier queue-workers renderer
param BARE pick legacy-agent debug-shell one-off
