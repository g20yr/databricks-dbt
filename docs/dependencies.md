# Dependencies

Python tooling uses **[uv](https://docs.astral.sh/uv/)** with packages from **PyPI only** (`pyproject.toml` → `https://pypi.org/simple`).

## Lockfile

| File | Purpose |
|------|---------|
| `pyproject.toml` | Direct dependencies (`dbt>=2.0.18`, `pyyaml`) |
| `uv.lock` | Reproducible resolves (commit after generating) |

Generate and commit before tagging a release:

```bash
UV_INDEX_URL=https://pypi.org/simple uv lock
uv sync --frozen
git add uv.lock
```

CI uses `uv sync --frozen` when `uv.lock` exists; otherwise it resolves from `pyproject.toml` and logs a reminder.

## dbt packages

`dbt deps` installs `packages.yml` (e.g. `dbt_utils`) into `dbt_packages/` (gitignored).

## Databricks job runtime

Bundle jobs pin `dbt==2.0.18` on serverless environment version `4` in `resources/dbt_workflows.yml`, independent of the local uv environment.