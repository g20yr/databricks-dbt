#!/usr/bin/env python3
"""Run a YAML workflow from pipelines/workflows/ (local orchestration)."""

from __future__ import annotations

import argparse
import os
import subprocess
import sys
from pathlib import Path

try:
    import yaml
except ImportError:
    print("Install PyYAML: uv add pyyaml", file=sys.stderr)
    sys.exit(1)

REPO_ROOT = Path(__file__).resolve().parents[1]
WORKFLOW_DIR = REPO_ROOT / "pipelines" / "workflows"


def load_dotenv(path: Path) -> None:
    if not path.is_file():
        return
    for line in path.read_text(encoding="utf-8").splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith("#") or "=" not in stripped:
            continue
        key, _, value = stripped.partition("=")
        os.environ.setdefault(key.strip(), value.strip())


def run_step(command: str, env: dict[str, str]) -> None:
    print(f"\n>> {command}\n")
    subprocess.run(
        command,
        shell=True,
        cwd=REPO_ROOT,
        env=env,
        check=True,
    )


def main() -> None:
    parser = argparse.ArgumentParser(description="Run a local dbt workflow YAML.")
    parser.add_argument(
        "workflow",
        nargs="?",
        default="medallion",
        help="Workflow name without .yaml (e.g. orch_medallion, worker_dev_sandbox, silver)",
    )
    parser.add_argument(
        "--target",
        default=os.environ.get("DBT_TARGET"),
        help="dbt target passed as DBT_TARGET (optional)",
    )
    args = parser.parse_args()

    workflow_path = WORKFLOW_DIR / f"{args.workflow}.yaml"
    if not workflow_path.is_file():
        print(f"Workflow not found: {workflow_path}", file=sys.stderr)
        sys.exit(1)

    spec = yaml.safe_load(workflow_path.read_text(encoding="utf-8"))
    env_block = spec.get("env", {})
    if env_block.get("load_dotenv"):
        load_dotenv(REPO_ROOT / ".env")

    os.environ.setdefault("DBT_PROFILES_DIR", str(REPO_ROOT / "profiles"))

    for key in env_block.get("require", []):
        if not os.environ.get(key):
            print(f"Missing required environment variable: {key}", file=sys.stderr)
            sys.exit(1)

    if args.target:
        os.environ["DBT_TARGET"] = args.target

    env = os.environ.copy()
    steps = spec["steps"]
    step_by_id = {step["id"]: step for step in steps}
    completed: set[str] = set()

    for step in steps:
        step_id = step["id"]
        needs = step.get("needs", [])
        if not all(dep in completed for dep in needs):
            print(f"Step {step_id} skipped: unmet dependencies {needs}", file=sys.stderr)
            sys.exit(1)
        run_step(step["run"], env)
        completed.add(step_id)

    print(f"\nWorkflow '{spec.get('id', args.workflow)}' finished successfully.")


if __name__ == "__main__":
    main()