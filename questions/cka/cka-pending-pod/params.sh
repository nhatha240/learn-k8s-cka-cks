# shellcheck shell=bash
param NSW word
derive NS "jobs-$NSW"
param APP pick analyzer encoder thumbnailer mailer
param FAULT pick requests node-selector pvc-class
param MEM pick 64Mi 96Mi 128Mi
