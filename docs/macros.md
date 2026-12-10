# Macros

Utility and maintenance macros for Databricks Delta + dbt v2.

## Sources & inspiration

| Idea | Reference |
|------|-----------|
| `zorder` model config + post-build `OPTIMIZE` | [dbt-databricks `optimize.sql`](https://github.com/databricks/dbt-databricks/blob/main/dbt/include/databricks/macros/relations/optimize.sql) |
| ZORDER / VACUUM cadence on silver & gold | [dbt on Databricks — optimize guide](https://docs.getdbt.com/guides/optimize-dbt-models-on-databricks) |
| Tagged batch `run-operation` maintenance | [dbt-iceberg-utils](https://github.com/teoria/dbt-iceberg-utils) metrics + optimize/vacuum pattern |
| `graph.nodes` cleanup / orphan patterns | [jerriek cleanup gist](https://gist.github.com/jerriek/2c9a4338f4af25871d4e65713ef3f351) |
| Fire-and-forget DDL (`fetch_result=False`) | [dbt statement blocks](https://docs.getdbt.com/reference/dbt-jinja-functions/statement-blocks) |

## Model config — `delta_managed()`

```sql
{{ config(**delta_managed(
    incremental=true,
    unique_key='id',
    zorder=['store_id', 'business_date'],
    tags=['gold', 'delta_maintenance'],
)) }}
```

- Sets Delta file format, merge incremental strategy, optional `zorder` / `liquid_clustered_by`.
- When `zorder` is set, **dbt-databricks** runs `OPTIMIZE … ZORDER BY` after the model build (unless `databricks_skip_optimize` is true).

## Delta maintenance macros (`macros/maintenance/`)

| Macro | Purpose |
|-------|---------|
| `optimize_delta` | `OPTIMIZE` with optional `ZORDER BY` and `WHERE` |
| `vacuum_delta` | `VACUUM … RETAIN n HOURS` |
| `analyze_delta` | `ANALYZE TABLE … COMPUTE STATISTICS` |
| `set_delta_tblproperties` / `enable_delta_auto_optimize` | Table properties / auto-compact |
| `repair_delta_table` | `REPAIR TABLE` (on-demand) |
| `log_delta_detail` | Log `DESCRIBE DETAIL` metrics |
| `run_delta_maintenance` | OPTIMIZE → ANALYZE → VACUUM for one relation |
| `run_delta_maintenance_by_tag` | Batch over models tagged `delta_maintenance` |
| `cleanup_dev_sandbox_schemas` | Drop `dev_sandbox_*` UC schemas |

### Variables (`dbt_project.yml`)

| Var | Default | Meaning |
|-----|---------|---------|
| `delta_vacuum_retain_hours` | `168` | VACUUM retain window |
| `databricks_skip_optimize` | `false` | Skip OPTIMIZE (adapter + macros) |
| `skip_delta_vacuum` | `false` | Skip VACUUM macros |
| `skip_delta_analyze` | `false` | Skip ANALYZE |
| `delta_maintenance_dry_run` | `false` | Log SQL only |

### Examples

```bash
# One model
uv run dbt run-operation run_delta_maintenance --args '{"relation": "fct_pos_sales"}'

# All models tagged delta_maintenance (used by Databricks worker job)
uv run dbt run-operation run_delta_maintenance_by_tag

# Dry run
uv run dbt run-operation optimize_delta --vars '{"delta_maintenance_dry_run": true}'
```

## Other utilities

| Macro | Purpose |
|-------|---------|
| `watermark_filter` | Incremental timestamp watermark |
| `audit_columns` | `_loaded_at`, `_run_id` |
| `clean_string` / `normalize_upper` | String hygiene |
| `cents_to_decimal` / `safe_divide` | Numeric helpers |
| `use_sandbox_schema` / `sandbox_schema_for` | Dev sandbox UC routing |

## Databricks jobs

- **`store_operations__worker__delta_maintenance`** — `run_delta_maintenance_by_tag`
- **`store_operations__orch__weekly_delta_maintenance`** — Sundays 07:00 UTC

Tag additional models with `delta_maintenance` and optional `zorder` in `delta_managed()` to include them in the batch.