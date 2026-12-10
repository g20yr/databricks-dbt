#!/usr/bin/env bash
# Post-merge build: refresh seeds if needed, build medallion layers, publish manifest.
set -euo pipefail
source "$(dirname "$0")/common.sh"
ci_install
export DBT_TARGET="${DBT_TARGET:-ci}"
ci_has_warehouse_credentials || {
  echo "ERROR: DBT_DATABRICKS_HOST, DBT_DATABRICKS_HTTP_PATH, and DBT_DATABRICKS_TOKEN are required."
  exit 1
}
uv run dbt seed --target "${DBT_TARGET}"
uv run dbt build --select path:models/silver --target "${DBT_TARGET}"
uv run dbt build --select path:models/gold --target "${DBT_TARGET}"
ci_publish_manifest
echo "CD build complete."