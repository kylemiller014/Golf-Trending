SELECT
    table_schema,
    COUNT(*) AS table_count
FROM information_schema.tables
WHERE table_schema IN ('raw', 'core', 'analytics', 'reporting')
  AND table_type = 'BASE TABLE'
GROUP BY table_schema
ORDER BY table_schema;