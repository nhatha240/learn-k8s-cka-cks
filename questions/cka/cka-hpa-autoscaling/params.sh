# shellcheck shell=bash
param NSW word
derive NS "scale-$NSW"
param APP pick image-resizer api-backend ws-hub
param MIN int 2 3
param MAX int 6 10
param CPU pick 50 60 70 80
param STAB pick 30 60 120 180
