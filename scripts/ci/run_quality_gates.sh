#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
ci_install
ci_quality_gates
ci_bundle_validate
echo "Quality gates passed."