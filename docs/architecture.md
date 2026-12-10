# Architecture

## Medallion data flow

```text
seeds (raw_* schemas)
        │
        ▼
   silver (slv_* incremental merge)
        │
        ▼
   gold (dims, facts, agg_store_daily)
```

| Layer | Responsibility | Materialization |
|-------|----------------|-----------------|
| Raw seeds | Simulated POS, gaming, labor ingest | Delta tables in `raw_*` schemas |
| Silver | Typed, deduplicated, incremental history | Managed Delta via `delta_managed()` |
| Gold | Analytics-ready star schema | Tables + tests |

## Orchestration

Two deployment surfaces share the same dbt project:

| Surface | When | Entry |
|---------|------|--------|
| **Local / CI** | Developer laptop, GitHub Actions, Azure DevOps | `scripts/ci/*`, `pipelines/workflows/*.yaml` |
| **Databricks Workflows** | Scheduled or ad hoc in the workspace | Asset Bundle jobs in `resources/dbt_workflows.yml` |

Medallion orchestration is **atomic**:

1. `store_operations__worker__silver` — `dbt seed` + silver `dbt build`
2. `store_operations__worker__gold` — gold `dbt build`
3. `store_operations__orch__medallion` — `sql_task` healthcheck + `run_job_task` workers only
4. `store_operations__orch__dev_sandbox` — sandbox build/test + DQ worker
5. `store_operations__orch__weekly_sandbox_cleanup` — drops `dev_sandbox_*` schemas (scheduled)

Dev/test routing: [dev-sandbox.md](dev-sandbox.md).

## Profiles

| File | Consumer |
|------|----------|
| `profiles/profiles.yml` | Local dev (`DBT_PROFILES_DIR=./profiles`) and CI targets `ci`, `dev`, `stg`, `prod`, `oauth` |
| `profiles.yml` (repo root) | Databricks **dbt_task** jobs (synced with the bundle) |

Workflow runs inject `DBT_HOST` and `DBT_ACCESS_TOKEN`. The root profile falls back to `DBT_DATABRICKS_HOST` / `DBT_DATABRICKS_TOKEN` for local parity.

## Unity Catalog

- **Catalogs** — `dev`, `stg`, `prod` (override via env / bundle `catalog` variable).
- **Schemas** — `raw_shared`, `raw_pos`, `raw_gaming`, `raw_labor`, `silver`, `gold`.
- **CI** — ephemeral schema per PR (`DBT_CI_SCHEMA`, e.g. `ci_pr_123`).

## CI/CD state

PR **slim builds** compare against `state/main/manifest.json` from the last successful staging CD on `main` (GitHub cache or Azure artifact). Nodes selected with `state:modified+` rebuild only changed subgraphs when credentials and baseline exist.

## Bundle lifecycle

- **`databricks bundle deploy`** creates/updates jobs defined under `resources/`. Jobs removed from git are **destroyed** on the next deploy (deployment state / terraform).
- **`scripts/ci/bundle_deploy.sh`** runs deploy, then **`bundle_prune_orphan_jobs.sh`** to delete `store_operations*` jobs in the workspace that are no longer listed in `resources/*.yml` (e.g. renamed jobs or retired bundle targets).

## Bundle sync boundaries

`databricks.yml` excludes secrets, CI metadata, and docs from workspace sync. Never place tokens in bundle variables committed to Git — use `databricks.vars.yml` (gitignored) or pipeline secrets.