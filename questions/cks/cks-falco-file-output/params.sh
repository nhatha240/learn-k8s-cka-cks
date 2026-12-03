# shellcheck shell=bash
param NODE pick lab-main-w1 lab-main-w2
param FILE pick /var/log/falco/alerts.json /var/log/falco/events.json /var/log/falco-sec/alerts.json
param PRIO pick warning notice
param NSW word
derive NS "falcofile-$NSW"
