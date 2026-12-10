#!/usr/bin/env bash
set -euo pipefail
TARGET="${1:?bundle target (dev|stg|prod)}"
source "$(dirname "$0")/common.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# Prefer gitignored databricks.local.yml (full workspace + variable defaults).
if [[ -f "${REPO_ROOT}/databricks.local.yml" ]]; then
  echo "Using databricks.local.yml for bundle deploy."
  databricks bundle deploy -t "${TARGET}" --auto-approve
else
  : "${DATABRICKS_BUNDLE_HOST:?}"
  : "${DATABRICKS_WAREHOUSE_ID:?}"
  : "${DATABRICKS_CATALOG:?}"
  : "${DATABRICKS_CLI_PROFILE:=DEFAULT}"

  databricks bundle deploy -t "${TARGET}" --auto-approve \
    --var="databricks_host=${DATABRICKS_BUNDLE_HOST}" \
    --var="warehouse_id=${DATABRICKS_WAREHOUSE_ID}" \
    --var="catalog=${DATABRICKS_CATALOG}" \
    --var="databricks_cli_profile=${DATABRICKS_CLI_PROFILE}"
fi

# Deploy drops resources removed from resources/*.yml (terraform state). Prune stray jobs too.
export PRUNE_PROFILE="${DATABRICKS_CLI_PROFILE:-}"
bash "$(dirname "$0")/bundle_prune_orphan_jobs.sh"

echo "Bundle deploy and prune finished for target ${TARGET}."