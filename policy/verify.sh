#!/usr/bin/env bash
set -euo pipefail
IMAGE="${1:?usage: verify.sh <IMAGE_REF>}"
export COSIGN_EXPERIMENTAL=1
echo "Verifying signature for $IMAGE"
cosign verify --certificate-oidc-issuer https://token.actions.githubusercontent.com                   --certificate-identity-regexp "https://github.com/.+"                   "$IMAGE"
echo "Verifying attestation (slsaprovenance) for $IMAGE"
cosign verify-attestation --type slsaprovenance "$IMAGE"
echo "OK ✅"
