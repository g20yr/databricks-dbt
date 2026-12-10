#!/usr/bin/env bash
# Shared CI environment (GitHub Actions & Azure DevOps).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$REPO_ROOT"

export DBT_PROFILES_DIR="${DBT_PROFILES_DIR:-${REPO_ROOT}/profiles}"
export UV_LINK_MODE="${UV_LINK_MODE:-copy}"

ci_install() {
  if ! command -v uv >/dev/null 2>&1; then
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="${HOME}/.local/bin:${PATH}"
  fi
  if [[ -f "${REPO_ROOT}/uv.lock" ]]; then
    uv sync --frozen
  else
    echo "Note: uv.lock not found — resolving from pyproject.toml (run: uv lock && commit)."
    uv sync
  fi
  uv run dbt deps
}

ci_quality_gates() {
  local gates_target="${DBT_GATES_TARGET:-gates}"
  uv run dbt parse --target "${gates_target}"
  uv run dbt lint --target "${gates_target}"
  if ci_has_warehouse_credentials; then
    local ci_target="${DBT_TARGET:-ci}"
    uv run dbt compile --target "${ci_target}"
    uv run dbt test --select test_type:unit --target "${ci_target}"
  else
    echo "No warehouse credentials; skipping dbt compile and unit tests (parse + lint only)."
  fi
  if find checks -maxdepth 1 -name '*.sql' -print -quit 2>/dev/null | grep -q .; then
    uv run dbt check
  else
    echo "No check SQL files; skipping dbt check."
  fi
}

ci_bundle_validate() {
  if ! command -v databricks >/dev/null 2>&1; then
    echo "Skipping bundle validate: Databricks CLI not installed."
    return 0
  fi
  if [[ ! -f "${REPO_ROOT}/databricks.local.yml" ]]; then
    cat > "${REPO_ROOT}/databricks.local.yml" <<'EOF'
# CI stub — developers use a gitignored databricks.local.yml (see databricks.local.example.yml).
variables:
  databricks_host:
    default: https://example.cloud.databricks.com
  databricks_cli_profile:
    default: DEFAULT
  warehouse_id:
    default: placeholder
  catalog:
    default: dev
EOF
  fi
  export DATABRICKS_HOST="${DATABRICKS_HOST:-${DATABRICKS_BUNDLE_HOST:-https://example.cloud.databricks.com}}"
  export DATABRICKS_TOKEN="${DATABRICKS_TOKEN:-ci-bundle-validate-placeholder}"
  mkdir -p "${HOME}/.databricks"
  printf '%s\n' '[DEFAULT]' "host = ${DATABRICKS_HOST}" "token = ${DATABRICKS_TOKEN}" > "${HOME}/.databrickscfg"
  databricks bundle validate -t dev \
    --var="databricks_host=${DATABRICKS_BUNDLE_HOST:-https://example.cloud.databricks.com}" \
    --var="warehouse_id=${DATABRICKS_WAREHOUSE_ID:-placeholder}" \
    --var="catalog=${DATABRICKS_CATALOG:-dev}"
}

ci_has_warehouse_credentials() {
  [[ -n "${DBT_DATABRICKS_HOST:-}" ]] \
    && [[ -n "${DBT_DATABRICKS_HTTP_PATH:-}" ]] \
    && [[ -n "${DBT_DATABRICKS_TOKEN:-}" ]]
}

ci_slim_build() {
  local state_dir="${1:-${REPO_ROOT}/state/main}"
  export DBT_TARGET="${DBT_TARGET:-ci}"

  if ! ci_has_warehouse_credentials; then
    echo "Warehouse credentials not set; skipping slim build (compile-only fallback)."
    if [[ -d "${state_dir}" ]] && [[ -f "${state_dir}/manifest.json" ]]; then
      uv run dbt build --select state:modified+ --defer --state "${state_dir}" --target ci || \
        uv run dbt compile --select state:modified+ --defer --state "${state_dir}" --target ci
    else
      echo "No baseline manifest at ${state_dir}; running compile for full project."
      uv run dbt compile --target ci
    fi
    return 0
  fi

  if [[ -d "${state_dir}" ]] && [[ -f "${state_dir}/manifest.json" ]]; then
    if git diff --name-only "${GITHUB_BASE_REF:-origin/main}"...HEAD 2>/dev/null | grep -q '^seeds/'; then
      uv run dbt seed --target ci
    fi
    uv run dbt build --select state:modified+ --defer --state "${state_dir}" --target ci
  else
    echo "No baseline manifest; running full CI build."
    uv run dbt seed --target ci
    uv run dbt build --select path:models/silver path:models/gold --target ci
  fi
}

ci_publish_manifest() {
  mkdir -p state/main
  if [[ -f target/manifest.json ]]; then
    cp target/manifest.json state/main/manifest.json
  fi
}