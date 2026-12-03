# shellcheck shell=bash
param NSW word
derive NS "crm-$NSW"
param APP pick crm-api lead-sync contact-import
param SECRET pick db-auth crm-db-creds postgres-login
param KEY pick password db-password pg-pass
param ENVN pick DB_PASSWORD POSTGRES_PASSWORD APP_DB_PASS
param MOUNT pick /etc/app/secrets /run/secrets/db /var/run/app-secret
