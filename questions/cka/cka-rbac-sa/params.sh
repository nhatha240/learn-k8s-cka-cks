# shellcheck shell=bash
param NSW word
derive NS "team-$NSW"
param SA pick deployer ci-bot reporter auditor syncer
param RES pick pods deployments configmaps services jobs
param VERBS sample 2 get list watch create update
derive ROLE "${SA}-role"
derive RB "${SA}-binding"
derive VERBS_CSV "${VERBS// /,}"
