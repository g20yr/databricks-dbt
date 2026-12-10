#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
ci_install
if [[ "${CI_SKIP_QUALITY_GATES:-}" != "true" ]]; then
  ci_quality_gates
  ci_bundle_validate
fi
ci_slim_build "${STATE_DIR:-state/main}"
echo "Slim PR build passed."