# shellcheck shell=bash
param W word
derive NSOLD "old-$W"
derive NSNEW "new-$W"
derive PV "archive-$W"
param PVC pick restored-data recovered archive-claim
param NODE pick lab-main-w1 lab-main-w2
param MARKW hex 10
derive MARK "record-$MARKW"
derive DIR "/srv/archive-$W"
