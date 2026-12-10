# Dev sandbox schemas

Use **`dev_sandbox`** for disposable dev builds and test artifacts without touching production-like `silver` / `gold` schemas.

## How routing works

| Mechanism | Behavior |
|-----------|----------|
| Target `dev_sandbox` | Profile output schema prefix from `DBT_DEV_SANDBOX_SCHEMA` (default `dev_sandbox`) |
| `--vars '{"use_sandbox_schema": true}'` | Same routing on `oauth` / `dev` targets |
| `generate_schema_name` | Maps model `+schema: silver` → `dev_sandbox_silver`, `raw_pos` → `dev_sandbox_raw_pos`, etc. |

## Local commands

```bash
export DBT_PROFILES_DIR=./profiles
export DBT_TARGET=dev_sandbox
export DBT_DEV_SANDBOX_SCHEMA=dev_sandbox
export DBT_RUN_ID=local-$(date +%Y%m%d)

# Orchestrated (build + test + optional DQ)
uv run python scripts/run_workflow.py orch_dev_sandbox

# Or single worker
uv run python scripts/run_workflow.py worker_dev_sandbox
```

One-off dbt:

```bash
uv run dbt build --target dev_sandbox --vars '{"use_sandbox_schema": true}'
uv run dbt test --target dev_sandbox --vars '{"use_sandbox_schema": true}'
```

## Weekly cleanup

Databricks job **`store_operations__orch__weekly_sandbox_cleanup`** (Sundays 06:00 UTC) runs worker **`store_operations__worker__sandbox_cleanup`**, which executes:

```bash
dbt run-operation cleanup_dev_sandbox_schemas --target dev_sandbox
```

Manual:

```bash
uv run python scripts/run_workflow.py worker_sandbox_cleanup
# dry-run style inspection: edit macro cleanup_dev_sandbox_schemas(dry_run=true)
```

## Macros

See `macros/dev_sandbox.sql`, `macros/audit_columns.sql`, and `macros/maintenance/cleanup_dev_sandbox.sql`.