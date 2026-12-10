# Pipelines

Workflow YAML files live in `pipelines/workflows/`. Naming:

| Prefix | Meaning |
|--------|---------|
| `worker_*` | Runs dbt or a sidecar task |
| `orch_*` | Chains workers only (no medallion dbt steps in the orchestrator) |

Run:

```bash
uv run python scripts/run_workflow.py orch_medallion
uv run python scripts/run_workflow.py worker_dev_sandbox
```

## Local workflows

| File | ID / tags |
|------|-----------|
| `worker_seed.yaml` | `worker`, `raw` |
| `silver.yaml` | `worker`, `silver` (alias) |
| `gold.yaml` | `worker`, `gold` |
| `worker_dev_sandbox.yaml` | `worker`, `dev_sandbox` |
| `worker_dq.yaml` | `worker`, `quality` |
| `worker_sandbox_cleanup.yaml` | `worker`, `maintenance` |
| `orch_medallion.yaml` | `orch`, `medallion` |
| `orch_dev_sandbox.yaml` | `orch`, `dev_sandbox` |
| `orch_weekly_cleanup.yaml` | `orch`, `maintenance` |
| `medallion.yaml` | alias → `orch_medallion` |

## Databricks jobs

See `resources/jobs_workers.yml`, `resources/jobs_orch.yml`, and `resources/jobs_maintenance.yml`. Job names mirror the IDs above (`store_operations__worker__*`, `store_operations__orch__*`).

Dev sandbox details: [docs/dev-sandbox.md](../docs/dev-sandbox.md).

## CI/CD

GitHub Actions / Azure DevOps use `scripts/ci/` — [docs/ci-cd.md](../docs/ci-cd.md).