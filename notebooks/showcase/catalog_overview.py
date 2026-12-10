# Databricks notebook source
# MAGIC %md
# MAGIC # Showcase — Notebook task
# MAGIC Sets a task value for downstream **For each** / branching demos.

# COMMAND ----------

import json

dbutils.widgets.text("catalog", "dev")
catalog = dbutils.widgets.get("catalog")

tables = spark.sql(f"SHOW TABLES IN {catalog}.silver").collect()
payload = {"catalog": catalog, "silver_table_count": len(tables)}
print(json.dumps(payload))

dbutils.jobs.taskValues.set(key="payload", value=json.dumps(payload))