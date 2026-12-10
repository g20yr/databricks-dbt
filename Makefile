.PHONY: sync deps gates slim cd bundle-dev help

help:
	@echo "Targets: sync, deps, gates, slim, cd, bundle-dev"

sync:
	uv sync

deps:
	uv run dbt deps

gates:
	bash scripts/ci/run_quality_gates.sh

slim:
	bash scripts/ci/run_slim_pr_build.sh

cd:
	bash scripts/ci/run_cd_build.sh

bundle-dev:
	bash scripts/ci/bundle_deploy.sh dev