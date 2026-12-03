# shellcheck shell=bash
param NSW word
derive NS "sched-$NSW"
param NODE pick lab-main-w1 lab-main-w2
param TKEY pick dedicated gpu team workload
param TVAL pick ml batch infra analytics
param EFFECT pick NoSchedule   # NoExecute would evict pods of other exam tasks
param LKEY pick disktype zone-class hw
param LVAL pick ssd fast premium
param POD pick special-job trainer cruncher indexer
