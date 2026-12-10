-- Showcase SQL task (static sanity check).
SELECT
  table_catalog,
  table_schema,
  COUNT(*) AS table_count
FROM system.information_schema.tables
WHERE table_catalog = 'dev'
  AND table_schema IN ('silver', 'gold')
GROUP BY table_catalog, table_schema
ORDER BY table_schema;