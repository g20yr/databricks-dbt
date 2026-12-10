# CI/CD

Enterprise-style delivery for this dbt v2 + Databricks project. Supports **GitHub Actions** and **Azure DevOps** with shared shell scripts under `scripts/ci/`.

## Pipelines

| Stage | GitHub Actions | Azure DevOps | Scripts |
|-------|----------------|--------------|---------|
| PR quality | `.github/workflows/ci-pr.yml` | `azure-pipelines/ci-pr.yml` | `run_quality_gates.sh`, `run_slim_pr_build.sh` |
| Staging CD | `.github/workflows/cd-staging.yml` | `azure-pipelines/cd-staging.yml` | `run_cd_build.sh`, `bundle_deploy.sh` |
| Production CD | `.github/workflows/cd-production.yml` | `azure-pipelines/cd-production.yml` | same |

## PR flow

1. **parse** — invalid project fails fast  
2. **lint** — `dbt lint` (dbt v2)  
3. **compile** — rendered SQL compiles  
4. **unit tests** — `dbt test --select test_type:unit`  
5. **bundle validate** — optional if Databricks CLI present  
6. **slim build** — `dbt build --select state:modified+ --defer --state state/main` when:
   - Secrets are configured, and  
   - A baseline `manifest.json` exists (from last `main` CD run, restored via cache/artifact)

If secrets are missing (e.g. fork PR), slim build degrades to **compile-only**.

## Slim CI / state

On merge to `main`, **CD staging** runs a full layer build and:

- Saves `state/main/manifest.json` to GitHub Actions cache (`dbt-manifest-main-*`)  
- Uploads artifact `dbt-manifest-main` (90-day retention)

PR workflows **restore** that cache so only modified nodes (+ downstream) rebuild in the `dev`/`ci` catalog.

## Required secrets

Configure in **GitHub** (Settings → Secrets and variables → Actions) or **Azure DevOps** (variable group, mark secret).

| Name | Purpose |
|------|---------|
| `DBT_DATABRICKS_HOST` | Workspace hostname (no `https://`) |
| `DBT_DATABRICKS_HTTP_PATH` | `/sql/1.0/warehouses/<id>` |
| `DBT_DATABRICKS_TOKEN` | Service principal or PAT for CI/CD |
| `DATABRICKS_BUNDLE_HOST` | `https://<workspace>.cloud.databricks.com` |
| `DATABRICKS_WAREHOUSE_ID` | Warehouse ID only (for bundle `warehouse_id`) |

### Recommended variables (non-secret)

| Name | Example |
|------|---------|
| `DBT_DATABRICKS_CATALOG` / `DBT_STG_CATALOG` / `DBT_PROD_CATALOG` | `dev`, `stg`, `prod` |
| `DEPLOY_DATABRICKS_BUNDLE` | `true` to enable bundle deploy job on staging |

### Databricks CI identity

Create a **service principal** with:

- `USE CATALOG`, `USE SCHEMA`, `CREATE TABLE`, `CREATE SCHEMA` on CI schemas  
- `CAN USE` on the SQL warehouse  
- Token stored as `DBT_DATABRICKS_TOKEN`

Use schema `DBT_CI_SCHEMA` (`ci_pr_<id>` on PRs, `ci_shared` default).

## GitHub Actions setup

1. Add secrets above.  
2. Optional variable `DEPLOY_DATABRICKS_BUNDLE=true`.  
3. Branch protection on `main`: require **CI — PR validation**.  
4. Production: create environment `production` with required reviewers; wire `cd-production.yml`.

## Azure DevOps setup

See **[azure-devops-variables.md](azure-devops-variables.md)** for the full variable group table.

1. Create variable group `dbt-databricks-ci` with secret variables (same names).  
2. Link pipelines:
   - PR: `azure-pipelines/ci-pr.yml`
   - Staging: `azure-pipelines/cd-staging.yml` on `main`
   - Prod: `azure-pipelines/cd-production.yml` (manual/release)
3. Create **environment** `production` with approvals.

## Local commands

```bash
bash scripts/ci/run_quality_gates.sh
bash scripts/ci/run_slim_pr_build.sh
bash scripts/ci/run_cd_build.sh
```

## Databricks bundle deploy (manual)

```bash
export DATABRICKS_BUNDLE_HOST=https://YOUR_WORKSPACE.cloud.databricks.com
export DATABRICKS_WAREHOUSE_ID=YOUR_ID
export DATABRICKS_CATALOG=dev
bash scripts/ci/bundle_deploy.sh dev
```

Jobs deployed: workers (`store_operations__worker__*`) and orchestrators (`store_operations__orch__*`). Medallion orchestrator chains silver → gold only.