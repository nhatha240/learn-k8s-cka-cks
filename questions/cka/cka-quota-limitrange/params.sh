# shellcheck shell=bash
param NSW word
derive NS "tenant-$NSW"
param PODS int 4 8
param REQCPU pick 1 2
param REQMEM pick 1Gi 2Gi
param DEFCPU pick 100m 200m 250m
param DEFMEM pick 64Mi 128Mi 256Mi
param MAXMEM pick 512Mi 768Mi 1Gi
