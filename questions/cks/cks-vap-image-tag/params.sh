# shellcheck shell=bash
param NSW word
derive NS "deploy-$NSW"
param POL pick pinned-images no-floating-tags image-pinning
param MODE pick tag digest
param MSG pick "use a pinned image" "floating image references are not allowed" "pin your images"
