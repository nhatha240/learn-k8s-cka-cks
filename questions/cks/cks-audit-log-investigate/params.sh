# shellcheck shell=bash
param NSW word
derive NS "hr-$NSW"
param SECRET pick payroll-db salary-export ssn-key
param USERS sample 3 alice bob carol dave erin frank grace heidi
param BADIDX int 0 2
derive LOG "/var/log/lab-audit/$NSW-audit.log"
derive OUT /opt/answers/cks-audit-log-investigate/user.txt
