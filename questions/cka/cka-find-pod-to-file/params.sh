# shellcheck shell=bash
param NSW word
derive NS "ops-$NSW"
param MODE pick restarts logline label
param ERR pick "ERROR db connection refused" "FATAL disk quota exceeded" "ERROR token expired"
param TEAM pick red blue green
derive OUT "/opt/answers/cka-find-pod-to-file/pod.txt"
