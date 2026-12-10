# Security

## Supported versions

Security fixes are applied on the `main` branch. Use the latest release tag for production.

## Reporting a vulnerability

**Do not open public GitHub issues for security problems.**

1. Open a [GitHub Security Advisory](https://docs.github.com/en/code-security/security-advisories/working-with-repository-advisories) (preferred for public repos), **or**
2. Contact the maintainers through GitHub private contact if enabled on the repository.

Include steps to reproduce, impact, and any suggested mitigation.

## Secrets and CI

- Never commit `.env`, tokens, or `databricks.vars.yml`.
- Use GitHub **Encrypted Secrets** or Azure DevOps **variable groups** (marked secret).
- Rotate Databricks service principal tokens regularly.
- Grant Unity Catalog privileges with least privilege (`dev` / `stg` / `prod` catalogs).