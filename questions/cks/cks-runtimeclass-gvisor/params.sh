# shellcheck shell=bash
param RC pick gvisor sandboxed untrusted
param NSW word
derive NS "untrusted-$NSW"
param APP pick plugin-runner user-scripts converter
