# shellcheck shell=bash
param NSW word
derive NS "apps-$NSW"
param APP pick frontend reporter thumbnailer mailer
param SA pick app-runtime web-sa shared-sa
param MODE pick serviceaccount pod
derive OTHER "kube-watcher"
