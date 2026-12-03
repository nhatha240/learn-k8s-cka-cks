# shellcheck shell=bash
param NSW word
derive NS "media-$NSW"
param PKG pick libssh2 apr-util libgd
param TARGET pick frontend fetcher legacy
param FORMAT pick spdx-json cyclonedx
derive DIR /opt/answers/cks-sbom-component
derive SBOM "/opt/answers/cks-sbom-component/$TARGET.sbom.json"
derive OUT /opt/answers/cks-sbom-component/deployment.txt
