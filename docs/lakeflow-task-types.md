# Lakeflow Jobs — task types & this project

Databricks **Workflows** were rebranded **Lakeflow Jobs** (2025). Jobs are DAGs of **tasks** plus **control flow** (If/else, For each). Official reference: [Configure tasks](https://docs.databricks.com/aws/en/jobs/configure-task), [Bundle task YAML](https://docs.databricks.com/aws/en/dev-tools/bundles/job-task-types).

## Task type matrix

| Task type | What it runs | In this repo? | Where / how |
|-----------|----------------|---------------|-------------|
| **dbt** | `dbt deps`, `seed`, `build`, `test`, `run-operation` | Yes | `resources/jobs_workers.yml` — all medallion work |
| **SQL** | Query, saved query, or `.sql` file on SQL warehouse | Yes | `sql_task` + `scripts/sql/*.sql` (orch healthcheck, DQ, showcase) |
| **Run job** | Another job (`run_job_task`) | Yes | `resources/jobs_orch.yml`, maintenance orchs |
| **Notebook** | Workspace or Git notebook | Yes | `notebooks/showcase/*.py`, task showcase job |
| **Python script** | `.py` on Spark (`spark_python_task`) | Yes | `scripts/showcase/hello_spark.py` (showcase cluster) |
| **If/else** | Branch on job state / task values | Yes | `condition_task` in `jobs_task_showcase.yml` |
| **For each** | Loop nested task per input | Yes | `for_each_task` over `silver`/`gold` schemas |
| **Python wheel** | Installed wheel entry point | Documented | Build a wheel → `python_wheel_task` + `libraries: whl:` (see below) |
| **JAR** | Spark JAR `main_class` | Documented | Ship JAR via `libraries` + `spark_jar_task` / Spark submit |
| **Spark Submit** | `spark-submit` style | Documented | `spark_submit_task` on job cluster when you have a classic Spark app |
| **Pipeline** | Lakeflow **Spark Declarative Pipeline** (SDP) | Plug-in | Set `lakeflow_pipeline_id` → add `pipeline_task` (see template below) |
| **Dashboard** | Refresh AI/BI dashboard | Plug-in | Set `databricks_dashboard_id` → `dashboard_task` |
| **dbt platform / dbt Cloud** | Remote dbt Cloud job | N/A | Requires dbt Cloud + `dbt_platform_task` credentials |
| **SQL alert** | Alert on warehouse | UI / API | Create alert in workspace; reference `query_id` in `sql_task` |
| **Power BI** | Refresh dataset | N/A | Workspace integration only |
| **Clean room notebook** | Clean-room asset | N/A | Specialized compliance feature |
| **Genie / AI function** (beta) | AI workspace features | N/A | Account-dependent previews |

### Already used in production paths

```text
store_operations__orch__medallion
  ├─ sql_task        warehouse healthcheck
  ├─ run_job_task    store_operations__worker__silver (dbt_task inside)
  └─ run_job_task    store_operations__worker__gold   (dbt_task inside)
```

## Showcase job (runs most bundle-friendly types)

**Job:** `store_operations__orch__task_showcase` (`resources/jobs_task_showcase.yml`)

```bash
databricks bundle deploy -t dev --auto-approve
databricks bundle run store_operations__orch__task_showcase -t dev
```

| Step | Task type |
|------|-----------|
| Schema counts | SQL file |
| Safe to continue? | If/else (`job.repair_count < 25`) |
| Catalog overview | Notebook (sets `taskValues`) |
| Validate project | dbt (`parse`) |
| Per-schema check | For each → Notebook |
| Gold table count | Spark Python script (single-node job cluster) |
| Smoke checks | Run job → `store_operations__worker__dq` (SQL tasks) |

Set **`showcase_spark_node_type_id`** in `databricks.local.yml` to a valid node type in your workspace (e.g. from **Compute → Create cluster**).

## How to add the remaining types

### Python wheel

1. Add a small package under `python/` with `pyproject.toml`.
2. Build: `uv build` → `dist/*.whl`.
3. In bundle:

```yaml
tasks:
  - task_key: wheel_task
    python_wheel_task:
      package_name: store_operations_showcase
      entry_point: main
    libraries:
      - whl: ./python/dist/store_operations_showcase-0.1.0-py3-none-any.whl
```

### Lakeflow Pipeline (`pipeline_task`)

When you have an SDP pipeline ID:

```yaml
- task_key: refresh_sdp
  pipeline_task:
    pipeline_id: ${var.lakeflow_pipeline_id}
    full_refresh: false
```

Set `lakeflow_pipeline_id` in `databricks.local.yml`. Keep ingestion/medallion in **dbt** unless you deliberately move a layer to SDP.

### Dashboard task

```yaml
- task_key: refresh_dashboard
  dashboard_task:
    dashboard_id: ${var.databricks_dashboard_id}
    warehouse_id: ${var.warehouse_id}
```

### JAR / Spark submit

Use a **job cluster** (same pattern as showcase Spark Python) and attach the JAR:

```yaml
libraries:
  - jar: /Volumes/catalog/schema/libs/my-app.jar
tasks:
  - task_key: spark_jar
    spark_jar_task:
      main_class_name: com.example.Main
    job_cluster_key: etl_cluster
```

## Design conventions in this repo

| Pattern | Convention |
|---------|------------|
| Medallion dbt | `store_operations__worker__*` (`dbt_task` only) |
| Orchestration | `store_operations__orch__*` (`run_job_task`, SQL gates — **no** duplicate dbt) |
| Maintenance | `run-operation` via `dbt_task` or weekly schedules |
| Demos / education | `task_showcase`, `notebooks/showcase/` |
| Deploy cleanup | Removed YAML → destroy on deploy + `bundle_prune_orphan_jobs.sh` |

## Local parity

`pipelines/workflows/*.yaml` maps to the same layers for laptop runs; only **Databricks-native** tasks (notebook, for-each, pipeline, dashboard) exist in bundle jobs.

## Further reading

- [dbt task on Databricks](https://docs.databricks.com/aws/en/jobs/tasks/dbt)
- [Notebook task](https://docs.databricks.com/aws/en/jobs/tasks/notebook)
- [If/else task](https://docs.databricks.com/aws/en/jobs/if-else)
- [For each task](https://docs.databricks.com/aws/en/jobs/for-each)