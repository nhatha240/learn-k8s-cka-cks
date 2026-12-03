# shellcheck shell=bash
param NSW word
derive NS "legacy-$NSW"
param KINDS sample 2 privileged hostpid hostnetwork hostipc
derive OUT /opt/answers/cks-privileged-workloads/deployments.txt
