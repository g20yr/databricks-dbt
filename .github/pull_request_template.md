## Summary

<!-- What changed and why -->

## Validation

- [ ] `bash scripts/ci/run_quality_gates.sh` (or CI green)
- [ ] Slim build / integration (if models or seeds changed and secrets available)
- [ ] Docs updated (if CI, bundle, or setup changed)

## dbt

- [ ] New/changed models have tests on grain keys
- [ ] Seeds change called out (may require full seed in CI)