#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$REPO_ROOT"

PROFILE="${DATABRICKS_CLI_PROFILE:-}"
if [[ -z "${PROFILE}" ]] && [[ -f "${REPO_ROOT}/databricks.local.yml" ]]; then
  PROFILE="$(
    grep -A1 'databricks_cli_profile:' "${REPO_ROOT}/databricks.local.yml" \
      | grep 'default:' \
      | sed -E 's/.*default:[[:space:]]*//' \
      | tr -d '"' \
      | tr -d ' '
  )"
fi
PROFILE="${PROFILE:-DEFAULT}"

EXPECTED_CSV="$(
  grep -hE '^[[:space:]]+name:[[:space:]]+store_operations' "${REPO_ROOT}"/resources/*.yml \
    | sed -E 's/^[[:space:]]+name:[[:space:]]+//' \
    | sort -u \
    | paste -sd, -
)"

if [[ -z "${EXPECTED_CSV}" ]]; then
  echo "No expected job names in resources/; skipping prune."
  exit 0
fi

echo "Pruning orphan store_operations jobs (profile=${PROFILE})..."
export EXPECTED_CSV
export DATABRICKS_PRUNE_PROFILE="${PROFILE}"

python3 <<'PY'
import json
import os
import subprocess
import sys

expected = set(os.environ["EXPECTED_CSV"].split(","))
profile = os.environ["DATABRICKS_PRUNE_PROFILE"]

proc = subprocess.run(
    ["databricks", "jobs", "list", "-p", profile, "--output", "json"],
    capture_output=True,
    text=True,
    check=True,
)
jobs = json.loads(proc.stdout)


def base_name(settings: dict) -> str:
    name = settings.get("name", "")
    if "] " in name:
        name = name.split("] ", 1)[-1]
    return name


deleted = 0
for job in jobs:
    settings = job.get("settings", {})
    short = base_name(settings)
    if "store_operations" not in short:
        continue
    job_id = job["job_id"]
    full = settings.get("name", short)
    if short in expected:
        print(f"  keep {full} ({job_id})")
        continue
    print(f"  delete orphan {full} ({job_id})")
    subprocess.run(
        ["databricks", "jobs", "delete", str(job_id), "-p", profile],
        check=True,
    )
    deleted += 1

print(f"Prune complete. Deleted {deleted} orphan job(s).")
PY