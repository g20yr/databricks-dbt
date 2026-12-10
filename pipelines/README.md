# Pipelines

## Local workflows (`pipelines/workflows/`)

Run with `scripts/run_workflow.py` (see root README).

| File | Runs |
|------|------|
| `silver.yaml` | seed + silver |
| `gold.yaml` | gold only |
| `medallion.yaml` | invokes silver then gold workflows |

## CI/CD

Production orchestration uses **GitHub Actions** or **Azure DevOps** — see [docs/ci-cd.md](../docs/ci-cd.md).

## Databricks

Deployed jobs mirror local layering; medallion uses `run_job_task` to chain silver → gold (no duplicate dbt commands).