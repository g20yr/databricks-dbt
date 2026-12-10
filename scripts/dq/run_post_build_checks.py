#!/usr/bin/env python3
"""Lightweight post-build data quality checks (invoked by DQ worker workflow)."""

from __future__ import annotations

import argparse
import json
import os
import sys
from dataclasses import dataclass


@dataclass(frozen=True)
class CheckResult:
    name: str
    passed: bool
    detail: str


def _env(name: str, default: str | None = None) -> str:
    value = os.environ.get(name, default)
    if value is None or value.strip() == "":
        print(f"Missing environment variable: {name}", file=sys.stderr)
        sys.exit(2)
    return value


def main() -> None:
    parser = argparse.ArgumentParser(description="Run post-build DQ checks.")
    parser.add_argument("--catalog", default=os.environ.get("DBT_DATABRICKS_CATALOG"))
    parser.add_argument("--sandbox-prefix", default=os.environ.get("DBT_DEV_SANDBOX_SCHEMA", "dev_sandbox"))
    args = parser.parse_args()

    catalog = args.catalog or _env("DBT_DATABRICKS_CATALOG", "dev")
    run_id = os.environ.get("DBT_RUN_ID", "manual")

    # Placeholder checks: extend with SQL warehouse queries via databricks-sql-connector in your workspace.
    results = [
        CheckResult("catalog_configured", bool(catalog), f"catalog={catalog}"),
        CheckResult("run_id_present", bool(run_id), f"run_id={run_id}"),
        CheckResult(
            "sandbox_prefix_valid",
            args.sandbox_prefix.replace("_", "").isalnum(),
            f"prefix={args.sandbox_prefix}",
        ),
    ]

    payload = {
        "catalog": catalog,
        "sandbox_prefix": args.sandbox_prefix,
        "run_id": run_id,
        "checks": [result.__dict__ for result in results],
        "passed": all(item.passed for item in results),
    }
    print(json.dumps(payload, indent=2))

    if not payload["passed"]:
        sys.exit(1)


if __name__ == "__main__":
    main()