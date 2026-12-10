# Databricks notebook source
# MAGIC %md
# MAGIC # Showcase — nested notebook inside **For each** task

# COMMAND ----------

dbutils.widgets.text("catalog", "dev")
dbutils.widgets.text("schema", "silver")
catalog = dbutils.widgets.get("catalog")
schema = dbutils.widgets.get("schema")

count = spark.sql(f"SHOW TABLES IN {catalog}.{schema}").count()
print(f"schema={schema} table_count={count}")