# Azure DevOps variable group

Create a variable group named **`dbt-databricks-ci`** and link it to all pipelines under `azure-pipelines/`.

## Secret variables

| Name | Notes |
|------|--------|
| `DBT_DATABRICKS_HOST` | Hostname only |
| `DBT_DATABRICKS_HTTP_PATH` | `/sql/1.0/warehouses/<id>` |
| `DBT_DATABRICKS_TOKEN` | SP or PAT for SQL + bundle |
| `DATABRICKS_BUNDLE_HOST` | Full `https://` workspace URL |
| `DATABRICKS_WAREHOUSE_ID` | Warehouse ID (not HTTP path) |

## Non-secret variables

| Name | Example |
|------|---------|
| `DBT_DATABRICKS_CATALOG` | `dev` |
| `DBT_STG_CATALOG` | `stg` |
| `DBT_PROD_CATALOG` | `prod` |
| `DEPLOY_DATABRICKS_BUNDLE` | `true` |

## Pipeline registration

| Pipeline file | Trigger |
|---------------|---------|
| `azure-pipelines/ci-pr.yml` | PR → `main` |
| `azure-pipelines/cd-staging.yml` | Push → `main` |
| `azure-pipelines/cd-production.yml` | Manual / release |

Grant the pipeline service account **use** permission on the variable group and on the **production** environment for approvals.