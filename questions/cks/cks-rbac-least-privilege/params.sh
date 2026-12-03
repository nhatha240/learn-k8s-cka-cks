# shellcheck shell=bash
param NSW word
derive NS "team-$NSW"
param SA pick ci-deployer release-bot gitops-agent
param MODE pick rolebinding clusterrolebinding
derive OLD "$SA-legacy"
param RES pick pods configmaps services
param ROLE pick deployer-minimal release-minimal ci-minimal
