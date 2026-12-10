"""Showcase — Spark Python script task (runs on a job cluster)."""

import json
import sys

from pyspark.sql import SparkSession


def main() -> None:
    catalog = sys.argv[1] if len(sys.argv) > 1 else "dev"
    spark = SparkSession.builder.getOrCreate()
    count = spark.sql(f"SHOW TABLES IN {catalog}.gold").count()
    print(json.dumps({"catalog": catalog, "gold_table_count": count}))


if __name__ == "__main__":
    main()