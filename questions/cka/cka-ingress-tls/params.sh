# shellcheck shell=bash
param NSW word
derive NS "secure-$NSW"
param HOSTW word
derive HOST "$HOSTW.secure.lab"
param APP pick vault-ui wallet portal
param SECRET pick site-tls web-cert ingress-cert
derive CERTDIR /opt/tls
