#!/usr/bin/env bash
set -euo pipefail
TARGET="${1:?bundle target (dev|stg|prod)}"
source "$(dirname "$0")/common.sh"

: "${DATABRICKS_BUNDLE_HOST:?}"
: "${DATABRICKS_WAREHOUSE_ID:?}"
: "${DATABRICKS_CATALOG:?}"
: "${DATABRICKS_CLI_PROFILE:=DEFAULT}"

databricks bundle deploy -t "${TARGET}" \
  --var="databricks_host=${DATABRICKS_BUNDLE_HOST}" \
  --var="warehouse_id=${DATABRICKS_WAREHOUSE_ID}" \
  --var="catalog=${DATABRICKS_CATALOG}" \
  --var="databricks_cli_profile=${DATABRICKS_CLI_PROFILE}"