# shellcheck shell=bash
param NSW word
derive NS "edge-$NSW"
param NODE pick lab-main-w1 lab-main-w2
param POD pick log-forwarder heartbeat updater
param FW word
param FH hex 8
derive TARGET "/var/lib/$FW/.cache/$FH.key"
derive OUT /opt/answers/cks-strace-syscalls/path.txt
