# shellcheck shell=bash
param NSW word
derive NS "billing-$NSW"
param SA pick invoice-worker payment-worker report-worker
param SECRET pick db-credentials smtp-password api-signing-key
param DECOYS sample 2 admin-token root-ca-key backup-key oauth-client
param ROLE pick read-one-secret secret-reader-narrow
