DROP TABLE IF EXISTS maintenance_log;
DROP TABLE IF EXISTS equipment;

CREATE TABLE equipment (
    equipment_id VARCHAR(10) PRIMARY KEY,
    name         VARCHAR(50),
    type         VARCHAR(30),
    area         VARCHAR(30),
    install_year INT
);

CREATE TABLE maintenance_log (
    event_id         INT PRIMARY KEY,
    equipment_id     VARCHAR(10) REFERENCES equipment(equipment_id),
    event_date       DATE,
    failure_cause    VARCHAR(40),
    maintenance_type VARCHAR(20),
    downtime_hrs     NUMERIC(6,1),
    repair_cost_inr  NUMERIC(12,0)
);

\copy equipment FROM 'equipment.csv' CSV HEADER
\copy maintenance_log FROM 'maintenance_log.csv' CSV HEADER