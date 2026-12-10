# Publishing checklist (open source)

Use this before making the repository **public** on GitHub.

## Repository hygiene

- [ ] When creating the **empty** GitHub repo, set **hash algorithm** to match your local repo (`git rev-parse --show-object-format` → usually `sha1`; this project tracks `main` as **sha256** on GitHub). A mismatch causes `fatal: the receiving end does not support this repository's hash algorithm`.
- [ ] Run `git status` — ensure **no** `.env`, `databricks.vars.yml`, `.databricks/`, `logs/`, `target/`, or `state/main/manifest.json`
- [ ] Search for private hostnames: `rg -i 'dbc-[a-f0-9]|artifactory|autodesk|@autodesk'`
- [ ] Generate `uv.lock` from PyPI only ([docs/dependencies.md](dependencies.md))
- [ ] Enable GitHub **secret scanning** and **dependency graph**

## GitHub Actions

1. Add secrets and variables from [ci-cd.md](ci-cd.md)
2. Branch protection on `main`: require **CI — PR validation**
3. Optional: `DEPLOY_DATABRICKS_BUNDLE=true` for staging bundle deploy
4. Create **production** environment with required reviewers for [cd-production.yml](../.github/workflows/cd-production.yml)

## Azure DevOps (optional)

1. Create variable group `dbt-databricks-ci` with the same secret names
2. Register three pipelines pointing at `azure-pipelines/ci-pr.yml`, `cd-staging.yml`, `cd-production.yml`
3. Approve **production** environment for CD production pipeline

## Databricks

1. Create service principal / CI token with least-privilege UC grants
2. Run `bash scripts/ci/bundle_deploy.sh dev` with local `databricks.vars.yml` after first clone
3. Point schedules at `store_operations__orch__medallion` (and optional `store_operations__orch__weekly_sandbox_cleanup`) in each workspace

## License

MIT — [LICENSE](../LICENSE). Seed data is synthetic and safe to distribute.