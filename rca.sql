\echo '--- 1. Pareto of failure causes ---'
SELECT failure_cause,
       COUNT(*) AS failures,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct,
       ROUND(100.0 * SUM(COUNT(*)) OVER (ORDER BY COUNT(*) DESC)
             / SUM(COUNT(*)) OVER (), 1) AS cumulative_pct
FROM maintenance_log
WHERE maintenance_type = 'Corrective'
GROUP BY 1 ORDER BY 2 DESC;

\echo '--- 2. Overheating share by month (Blast Furnace + Coke Oven) ---'
SELECT EXTRACT(MONTH FROM m.event_date)::int AS month,
       COUNT(*) FILTER (WHERE m.failure_cause = 'Overheating') AS overheating,
       COUNT(*) AS total,
       ROUND(100.0 * COUNT(*) FILTER (WHERE m.failure_cause = 'Overheating')
             / COUNT(*), 1) AS overheating_pct
FROM maintenance_log m
JOIN equipment e USING (equipment_id)
WHERE e.area IN ('Blast Furnace', 'Coke Oven')
  AND m.maintenance_type = 'Corrective'
GROUP BY 1 ORDER BY 1;

\echo '--- 3. Why EQ005 fails ---'
SELECT failure_cause,
       COUNT(*) AS failures,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct
FROM maintenance_log
WHERE equipment_id = 'EQ005' AND maintenance_type = 'Corrective'
GROUP BY 1 ORDER BY 2 DESC;

\echo '--- 4. Repeat failures (same asset, same cause, within 30 days) ---'
WITH f AS (
  SELECT equipment_id, failure_cause, event_date,
         LAG(event_date) OVER (PARTITION BY equipment_id, failure_cause
                               ORDER BY event_date) AS prev_date
  FROM maintenance_log
  WHERE maintenance_type = 'Corrective'
)
SELECT equipment_id,
       COUNT(*) AS failures,
       COUNT(*) FILTER (WHERE event_date - prev_date <= 30) AS repeat_failures,
       ROUND(100.0 * COUNT(*) FILTER (WHERE event_date - prev_date <= 30)
             / COUNT(*), 1) AS repeat_pct
FROM f
GROUP BY 1 ORDER BY 3 DESC LIMIT 5;