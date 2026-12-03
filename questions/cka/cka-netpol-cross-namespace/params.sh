# shellcheck shell=bash
param W word
derive NSDB "data-$W"
derive NSAPP "apps-$W"
derive NSOTHER "sandbox-$W"
param TEAM pick payments search identity
param PORT int 6000 6999
param NP pick allow-team-apps db-from-apps cross-ns-db
