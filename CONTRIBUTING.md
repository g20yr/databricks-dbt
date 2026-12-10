# Contributing

Thank you for contributing to this open reference implementation.

## Development setup

```bash
uv sync   # or: uv sync --frozen after uv.lock exists
cp .env.example .env   # local only — never commit
cp databricks.vars.example.yml databricks.vars.yml   # optional, gitignored — for bundle deploy
pre-commit install
```

## Before opening a PR

1. `bash scripts/ci/run_quality_gates.sh`
2. If you have Databricks CI credentials: `bash scripts/ci/run_slim_pr_build.sh`
3. Update docs when changing CI, bundle targets, or profile outputs.

## Branching

- Base branch: `main`
- Use concise branch names: `feature/…`, `fix/…`, `docs/…`

## Code style

- **dbt v2**: `dbt lint` must pass (enforced in CI).
- One SQL file per model; YAML in `models/schema.yml` (or split by layer if it grows).
- Medallion rules: silver cleans; gold serves; orchestration jobs do not embed duplicate dbt steps.

## CI expectations

PR pipelines run quality gates always. Slim `state:modified+` builds run when repository secrets are configured (see [docs/ci-cd.md](docs/ci-cd.md)).