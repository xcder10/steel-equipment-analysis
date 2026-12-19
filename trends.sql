\echo '--- 1. Monthly trend ---'
SELECT date_trunc('month', event_date)::date AS month,
       COUNT(*) AS failures,
       ROUND(SUM(downtime_hrs), 1) AS total_downtime_hrs,
       ROUND(AVG(downtime_hrs), 2) AS mttr_hrs
FROM maintenance_log
WHERE maintenance_type = 'Corrective'
GROUP BY 1 ORDER BY 1;

\echo '--- 2. By plant area ---'
SELECT e.area,
       COUNT(*) AS failures,
       ROUND(SUM(m.downtime_hrs), 1) AS total_downtime_hrs,
       ROUND(AVG(m.downtime_hrs), 2) AS mttr_hrs,
       ROUND(SUM(m.repair_cost_inr) / 100000, 1) AS cost_lakh_inr
FROM maintenance_log m
JOIN equipment e USING (equipment_id)
WHERE m.maintenance_type = 'Corrective'
GROUP BY 1 ORDER BY 3 DESC;

\echo '--- 3. Worst 10 assets by MTBF ---'
SELECT e.equipment_id, e.name, e.area,
       COUNT(*) AS failures,
       ROUND(AVG(m.downtime_hrs), 2) AS mttr_hrs,
       ROUND((730 * 24 - SUM(m.downtime_hrs)) / COUNT(*), 1) AS mtbf_hrs
FROM maintenance_log m
JOIN equipment e USING (equipment_id)
WHERE m.maintenance_type = 'Corrective'
GROUP BY 1, 2, 3
ORDER BY mtbf_hrs ASC
LIMIT 10;