# shellcheck shell=bash
param NSW word
derive NS "shop-$NSW"
param BAD pick cart catalog reviews search
param FILE pick /etc/shadow /etc/sudoers /etc/pam.conf
derive OUT /opt/answers/cks-falco-find-workload/deployment.txt
