# store_operations

Open reference implementation: **dbt v2** + **Databricks** medallion lakehouse (POS, gaming, labor) with **enterprise CI/CD**, **slim PR builds**, and **Databricks Asset Bundle** workflows.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

## Features

- **Medallion layout**: `raw_*` (seeds) → `silver` → `gold` (dims, facts, aggregates)
- **Managed Delta**, incremental merge via `delta_managed()` macro
- **Atomic workflows**: silver and gold jobs; medallion **orchestrates** (`run_job_task`)
- **CI/CD**: GitHub Actions + Azure DevOps, shared `scripts/ci/`
- **Slim PR builds**: `state:modified+` with defer + manifest from `main`
- **Quality gates**: `dbt parse`, `dbt lint`, compile, unit tests, bundle validate

## Quick start (local)

```bash
uv sync
cp .env.example .env          # fill in host, http_path, catalog — never commit
export DBT_PROFILES_DIR=./profiles
uv run dbt debug --target oauth   # or dev with PAT
uv run python scripts/run_workflow.py orch_medallion
# Dev builds in isolated schemas: docs/dev-sandbox.md
uv run python scripts/run_workflow.py orch_dev_sandbox
```

## Unity Catalog layout

| Schema | Content |
|--------|---------|
| `raw_shared`, `raw_pos`, `raw_gaming`, `raw_labor` | Sample seeds |
| `silver` | Cleaned incremental models |
| `gold` | Dimensions, facts, `agg_store_daily` |

Use catalogs `dev` / `stg` / `prod` per environment (override via env vars).

## Project structure

```
models/silver|gold/     dbt models
seeds/raw_*/            simulated ingest
macros/                 delta_managed, schema helpers
profiles/               local & CI profiles (not tokens)
profiles.yml            Databricks Workflow jobs (root)
resources/              bundle job definitions
pipelines/workflows/    local YAML orchestration
scripts/ci/             CI/CD entrypoints
.github/workflows/      GitHub Actions
azure-pipelines/        Azure DevOps
docs/ci-cd.md           Secrets & pipeline setup
```

## Documentation

| Doc | Topic |
|-----|--------|
| [docs/macros.md](docs/macros.md) | Delta maintenance (OPTIMIZE, VACUUM, ZORDER) & utilities |
| [docs/lakeflow-task-types.md](docs/lakeflow-task-types.md) | Lakeflow Job task types + showcase workflow |
| [docs/architecture.md](docs/architecture.md) | Medallion flow, profiles, orchestration |
| [docs/ci-cd.md](docs/ci-cd.md) | GitHub Actions + Azure DevOps |
| [docs/azure-devops-variables.md](docs/azure-devops-variables.md) | Variable group setup |
| [docs/dependencies.md](docs/dependencies.md) | uv / lockfile |
| [docs/publishing.md](docs/publishing.md) | Pre-public checklist |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Dev workflow |
| [SECURITY.md](SECURITY.md) | Reporting vulnerabilities |

## CI/CD

See **[docs/ci-cd.md](docs/ci-cd.md)** for secrets, slim CI, and platform setup.

```bash
make gates    # local PR gates
make slim     # slim build (needs credentials + manifest)
make cd       # full staging build
```

| Command | Purpose |
|---------|---------|
| `bash scripts/ci/run_quality_gates.sh` | PR gates (no warehouse required) |
| `bash scripts/ci/run_slim_pr_build.sh` | Slim build with `state/main` manifest |
| `bash scripts/ci/run_cd_build.sh` | Full silver + gold on merge |
| `bash scripts/ci/bundle_deploy.sh stg` | Deploy Databricks jobs |

**Pre-commit:** `pre-commit install` → parse + lint on commit.

## Databricks Workflows (bundle)

```bash
cp databricks.vars.example.yml databricks.vars.yml   # local only, gitignored
export DATABRICKS_BUNDLE_HOST=https://YOUR_WORKSPACE.cloud.databricks.com
export DATABRICKS_WAREHOUSE_ID=YOUR_WAREHOUSE_ID
export DATABRICKS_CATALOG=dev
bash scripts/ci/bundle_deploy.sh dev
```

Jobs use `__worker__` / `__orch__` prefixes — e.g. `store_operations__worker__silver`, `store_operations__orch__medallion`, `store_operations__orch__weekly_sandbox_cleanup`.

## Publishing this repo

Before making the repository public:

1. Configure GitHub/Azure secrets per `docs/ci-cd.md` (never commit real values)
2. Confirm `.env`, `databricks.vars.yml`, and `.databricks/` are not tracked
3. Regenerate lockfile from PyPI: `UV_INDEX_URL=https://pypi.org/simple uv lock` (or enable the **refresh uv.lock** workflow)
4. Walk through [docs/publishing.md](docs/publishing.md)

## License

MIT — see [LICENSE](LICENSE). Sample data is synthetic.