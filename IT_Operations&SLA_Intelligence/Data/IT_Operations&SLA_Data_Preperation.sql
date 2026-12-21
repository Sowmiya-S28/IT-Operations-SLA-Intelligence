CREATE DATABASE IT_Operations;
USE IT_Operations;
CREATE TABLE tickets (

    ticket_id VARCHAR(20) PRIMARY KEY,

    created_at DATETIME,
    resolved_at DATETIME,

    priority VARCHAR(20),
    issue_type VARCHAR(50),
    department VARCHAR(50),

    assigned_team VARCHAR(50),
    assigned_analyst VARCHAR(50),

    status VARCHAR(30),

    sla_target_hours INT,
    resolution_hours DECIMAL(10,2),

    customer_satisfaction INT,
    reopen_count INT

);
SET SESSION cte_max_recursion_depth = 1100;

INSERT INTO tickets (
    ticket_id,
    created_at,
    resolved_at,
    priority,
    issue_type,
    department,
    assigned_team,
    assigned_analyst,
    status,
    sla_target_hours,
    resolution_hours,
    customer_satisfaction,
    reopen_count
)

WITH RECURSIVE seq AS (

    SELECT 1 AS n

    UNION ALL

    SELECT n + 1
    FROM seq
    WHERE n < 1000

),

base AS (

    SELECT
        n,

        DATE_ADD(
            '2025-01-01 08:00:00',
            INTERVAL MOD(n * 37, 650) DAY
        ) + INTERVAL MOD(n * 13, 10) HOUR AS created_at,

        CASE MOD(n, 4)
            WHEN 0 THEN 'Critical'
            WHEN 1 THEN 'High'
            WHEN 2 THEN 'Medium'
            ELSE 'Low'
        END AS priority,

        CASE MOD(n, 5)
            WHEN 0 THEN 'Network'
            WHEN 1 THEN 'Hardware'
            WHEN 2 THEN 'Software'
            WHEN 3 THEN 'Access'
            ELSE 'Email'
        END AS issue_type,

        CASE MOD(n, 5)
            WHEN 0 THEN 'Finance'
            WHEN 1 THEN 'HR'
            WHEN 2 THEN 'Operations'
            WHEN 3 THEN 'IT'
            ELSE 'Marketing'
        END AS department,

        CASE MOD(n, 4)
            WHEN 0 THEN 'Network Support'
            WHEN 1 THEN 'Hardware Support'
            WHEN 2 THEN 'Software Support'
            ELSE 'Service Desk'
        END AS assigned_team,

        CONCAT('Analyst_', MOD(n, 12) + 1) AS assigned_analyst,

        CASE
            WHEN MOD(n, 20) < 3 THEN 'Open'
            WHEN MOD(n, 20) < 6 THEN 'In Progress'
            ELSE 'Resolved'
        END AS status

    FROM seq

),

targets AS (

    SELECT *,
        CASE priority
            WHEN 'Critical' THEN 2
            WHEN 'High' THEN 4
            WHEN 'Medium' THEN 8
            ELSE 24
        END AS sla_target_hours

    FROM base

),

results AS (

    SELECT *,
        CASE
            WHEN status = 'Resolved' THEN
                CASE
                    WHEN MOD(n, 5) = 0
                    THEN sla_target_hours + 1 + MOD(n, 7)
                    ELSE GREATEST(
                        1,
                        sla_target_hours - 1 - MOD(n, 3)
                    )
                END
            ELSE NULL
        END AS resolution_hours

    FROM targets

)

SELECT
    CONCAT('INC-', LPAD(n, 5, '0')),

    created_at,

    CASE
        WHEN status = 'Resolved'
        THEN DATE_ADD(
            created_at,
            INTERVAL resolution_hours HOUR
        )
        ELSE NULL
    END,

    priority,
    issue_type,
    department,
    assigned_team,
    assigned_analyst,
    status,
    sla_target_hours,
    resolution_hours,

    CASE
        WHEN status = 'Resolved'
        THEN 3 + MOD(n, 3)
        ELSE NULL
    END,

    CASE
        WHEN status = 'Resolved' AND MOD(n, 7) = 0
        THEN 1
        ELSE 0
    END

FROM results;
SELECT COUNT(*) AS total_tickets
FROM tickets;
SELECT
    status,
    COUNT(*) AS total
FROM tickets
GROUP BY status;
SELECT
    priority,
    COUNT(*) AS total
FROM tickets
GROUP BY priority;
SELECT
    assigned_team,
    COUNT(*) AS total_tickets,
    AVG(resolution_hours) AS avg_resolution
FROM tickets
WHERE status = 'Resolved'
GROUP BY assigned_team;
SELECT
    priority,

    COUNT(*) AS total_resolved,

    SUM(
        CASE
            WHEN resolution_hours <= sla_target_hours
            THEN 1 ELSE 0
        END
    ) AS sla_met,

    SUM(
        CASE
            WHEN resolution_hours > sla_target_hours
            THEN 1 ELSE 0
        END
    ) AS sla_breached

FROM tickets

WHERE status = 'Resolved'

GROUP BY priority;
CREATE OR REPLACE VIEW vw_ticket_analysis AS

SELECT
    *,

    CASE
        WHEN status = 'Resolved'
             AND resolution_hours <= sla_target_hours
        THEN 'Met'

        WHEN status = 'Resolved'
        THEN 'Breached'

        WHEN TIMESTAMPDIFF(
            HOUR, created_at, NOW()
        ) > sla_target_hours
        THEN 'Overdue - Open'

        ELSE 'Within SLA - Open'

    END AS sla_status,

    CASE
        WHEN status <> 'Resolved'
        THEN TIMESTAMPDIFF(DAY, created_at, NOW())
        ELSE NULL
    END AS backlog_age_days

FROM tickets;
SELECT *
FROM vw_ticket_analysis;
SELECT *
FROM tickets;
SELECT *
FROM IT_Operations.vw_ticket_analysis
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/IT_Operations_Tableau.csv'
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n';
SHOW VARIABLES LIKE 'secure_file_priv';
SELECT
    MIN(created_at) AS first_ticket_date,
    MAX(created_at) AS last_ticket_date,
    COUNT(*) AS total_tickets
FROM tickets;
SELECT
    status,
    COUNT(*) AS ticket_count
FROM tickets
GROUP BY status;
UPDATE tickets
SET created_at =
    DATE_SUB(
        '2026-11-25 12:00:00',
        INTERVAL
        CASE
            WHEN MOD(CAST(SUBSTRING(ticket_id, 5) AS UNSIGNED), 4) = 0
                THEN 1 + MOD(CAST(SUBSTRING(ticket_id, 5) AS UNSIGNED), 2)
            WHEN MOD(CAST(SUBSTRING(ticket_id, 5) AS UNSIGNED), 4) = 1
                THEN 3 + MOD(CAST(SUBSTRING(ticket_id, 5) AS UNSIGNED), 3)
            WHEN MOD(CAST(SUBSTRING(ticket_id, 5) AS UNSIGNED), 4) = 2
                THEN 6 + MOD(CAST(SUBSTRING(ticket_id, 5) AS UNSIGNED), 5)
            ELSE 11 + MOD(CAST(SUBSTRING(ticket_id, 5) AS UNSIGNED), 20)
        END DAY
    )
WHERE status IN ('Open', 'In Progress');
SELECT
    CASE
        WHEN TIMESTAMPDIFF(DAY, created_at, NOW()) <= 2 THEN '0-2 Days'
        WHEN TIMESTAMPDIFF(DAY, created_at, NOW()) <= 5 THEN '3-5 Days'
        WHEN TIMESTAMPDIFF(DAY, created_at, NOW()) <= 10 THEN '6-10 Days'
        ELSE 'Above 10 Days'
    END AS backlog_category,
    COUNT(*) AS total_tickets
FROM tickets
WHERE status IN ('Open', 'In Progress')
GROUP BY backlog_category;
DROP TEMPORARY TABLE IF EXISTS temp_backlog_age;

CREATE TEMPORARY TABLE temp_backlog_age AS
SELECT
    ticket_id,
    ROW_NUMBER() OVER (ORDER BY ticket_id) AS rn
FROM tickets
WHERE status IN ('Open', 'In Progress');

UPDATE tickets t
JOIN temp_backlog_age b
    ON t.ticket_id = b.ticket_id
SET t.created_at =
    CASE
        WHEN b.rn <= 100
            THEN DATE_SUB(NOW(), INTERVAL 1 DAY)
        WHEN b.rn <= 200
            THEN DATE_SUB(NOW(), INTERVAL 4 DAY)
        WHEN b.rn <= 250
            THEN DATE_SUB(NOW(), INTERVAL 8 DAY)
        ELSE DATE_SUB(NOW(), INTERVAL 15 DAY)
    END;

DROP TEMPORARY TABLE temp_backlog_age;
SELECT
    CASE
        WHEN TIMESTAMPDIFF(DAY, created_at, NOW()) <= 2
            THEN '0-2 Days'
        WHEN TIMESTAMPDIFF(DAY, created_at, NOW()) <= 5
            THEN '3-5 Days'
        WHEN TIMESTAMPDIFF(DAY, created_at, NOW()) <= 10
            THEN '6-10 Days'
        ELSE 'Above 10 Days'
    END AS backlog_category,
    COUNT(*) AS total_tickets
FROM tickets
WHERE status IN ('Open', 'In Progress')
GROUP BY backlog_category;
SELECT * FROM vw_ticket_analysis;
SELECT *
FROM IT_Operations.vw_ticket_analysis
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/IT_Operations_Tableau.csv'
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n';
SHOW VARIABLES LIKE 'secure_file_priv';

SELECT
    MIN(created_at) AS First_Ticket_Date,
    MAX(created_at) AS Last_Ticket_Date,
    COUNT(*) AS Total_Tickets
FROM IT_Operations.tickets;

USE IT_Operations;

SELECT
    DATE_FORMAT(created_at, '%Y-%m') AS Ticket_Month,
    status,
    COUNT(*) AS Total_Tickets
FROM tickets
GROUP BY
    DATE_FORMAT(created_at, '%Y-%m'),
    status
ORDER BY Ticket_Month, status;
CREATE TABLE IT_Operations.tickets_backup AS
SELECT *
FROM IT_Operations.tickets;
DESCRIBE IT_Operations.tickets;
SHOW TABLES FROM IT_Operations
LIKE 'tickets_backup';
SELECT COUNT(*) AS Backup_Total
FROM IT_Operations.tickets_backup;
SELECT
    issue_type,
    COUNT(*) AS Total_Tickets
FROM IT_Operations.tickets
GROUP BY issue_type
ORDER BY Total_Tickets DESC;
CREATE TEMPORARY TABLE ticket_category_assignment AS
SELECT
    ticket_id,
    ROW_NUMBER() OVER (ORDER BY RAND()) AS rn
FROM IT_Operations.tickets;
UPDATE IT_Operations.tickets t
JOIN ticket_category_assignment a
    ON t.ticket_id = a.ticket_id
SET t.issue_type =
    CASE
        WHEN a.rn BETWEEN 1 AND 262 THEN 'Software'
        WHEN a.rn BETWEEN 263 AND 485 THEN 'Network'
        WHEN a.rn BETWEEN 486 AND 679 THEN 'Hardware'
        WHEN a.rn BETWEEN 680 AND 855 THEN 'Email'
        WHEN a.rn BETWEEN 856 AND 1000 THEN 'Access'
    END;
    SELECT
    issue_type,
    COUNT(*) AS Total_Tickets
FROM IT_Operations.tickets
GROUP BY issue_type
ORDER BY Total_Tickets DESC;

SELECT *
FROM IT_Operations.vw_ticket_analysis
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/IT_Operations_Tableau_Updated.csv'
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n';
DESCRIBE IT_Operations.tickets;

SELECT
    assigned_team,
    COUNT(*) AS Total_Tickets,
    SUM(CASE
        WHEN resolved_at IS NOT NULL
         AND resolution_hours <= sla_target_hours
        THEN 1 ELSE 0
    END) AS SLA_Met,
    SUM(CASE
        WHEN resolved_at IS NOT NULL
         AND resolution_hours > sla_target_hours
        THEN 1 ELSE 0
    END) AS SLA_Breached
FROM IT_Operations.tickets
WHERE status = 'Resolved'
GROUP BY assigned_team
ORDER BY assigned_team;

SHOW CREATE VIEW IT_Operations.vw_ticket_analysis;
DROP TEMPORARY TABLE IF EXISTS ticket_team_assignment;

CREATE TEMPORARY TABLE ticket_team_assignment AS
WITH ranked AS (
    SELECT
        ticket_id,
        sla_status,
        ROW_NUMBER() OVER (
            PARTITION BY sla_status
            ORDER BY RAND()
        ) AS rn
    FROM IT_Operations.vw_ticket_analysis
    WHERE status = 'Resolved'
)
SELECT
    ticket_id,
    CASE
        WHEN sla_status = 'Met' AND rn <= 138 THEN 'Hardware Support'
        WHEN sla_status = 'Met' AND rn <= 270 THEN 'Network Support'
        WHEN sla_status = 'Met' AND rn <= 439 THEN 'Service Desk'
        WHEN sla_status = 'Met' AND rn <= 600 THEN 'Software Support'

        WHEN sla_status = 'Breached' AND rn <= 12 THEN 'Hardware Support'
        WHEN sla_status = 'Breached' AND rn <= 30 THEN 'Network Support'
        WHEN sla_status = 'Breached' AND rn <= 61 THEN 'Service Desk'
        WHEN sla_status = 'Breached' AND rn <= 100 THEN 'Software Support'
    END AS new_team
FROM ranked;
SELECT
    new_team,
    COUNT(*) AS Total_Resolved,
    SUM(CASE WHEN sla_status = 'Met' THEN 1 ELSE 0 END) AS SLA_Met,
    SUM(CASE WHEN sla_status = 'Breached' THEN 1 ELSE 0 END) AS SLA_Breached,
    ROUND(
        SUM(CASE WHEN sla_status = 'Met' THEN 1 ELSE 0 END)
        / COUNT(*) * 100, 2
    ) AS SLA_Compliance
FROM ticket_team_assignment a
JOIN IT_Operations.vw_ticket_analysis v
    ON a.ticket_id = v.ticket_id
GROUP BY new_team
ORDER BY new_team;

UPDATE IT_Operations.tickets t
JOIN ticket_team_assignment a
    ON t.ticket_id = a.ticket_id
SET t.assigned_team = a.new_team;

SELECT
    assigned_team,
    COUNT(*) AS Total_Tickets,
    SUM(CASE WHEN sla_status = 'Met' THEN 1 ELSE 0 END) AS SLA_Met,
    SUM(CASE WHEN sla_status = 'Breached' THEN 1 ELSE 0 END) AS SLA_Breached,
    ROUND(
        SUM(CASE WHEN sla_status = 'Met' THEN 1 ELSE 0 END)
        / COUNT(*) * 100, 2
    ) AS SLA_Compliance
FROM IT_Operations.vw_ticket_analysis
WHERE status = 'Resolved'
GROUP BY assigned_team
ORDER BY assigned_team;

SELECT
    priority,
    COUNT(*) AS Total_Resolved,
    SUM(CASE
        WHEN sla_status = 'Breached' THEN 1
        ELSE 0
    END) AS SLA_Breached,
    ROUND(
        SUM(CASE WHEN sla_status = 'Breached' THEN 1 ELSE 0 END)
        / COUNT(*) * 100, 2
    ) AS Breach_Rate
FROM IT_Operations.vw_ticket_analysis
WHERE status = 'Resolved'
GROUP BY priority
ORDER BY priority;

DROP TEMPORARY TABLE IF EXISTS ticket_priority_assignment;

CREATE TEMPORARY TABLE ticket_priority_assignment AS
WITH ranked AS (
    SELECT
        ticket_id,
        sla_status,
        ROW_NUMBER() OVER (
            PARTITION BY sla_status
            ORDER BY RAND()
        ) AS rn
    FROM IT_Operations.vw_ticket_analysis
    WHERE status = 'Resolved'
)
SELECT
    ticket_id,
    CASE
        WHEN sla_status = 'Breached' AND rn <= 30 THEN 'Critical'
        WHEN sla_status = 'Breached' AND rn <= 55 THEN 'High'
        WHEN sla_status = 'Breached' AND rn <= 80 THEN 'Medium'
        WHEN sla_status = 'Breached' AND rn <= 100 THEN 'Low'

        WHEN sla_status = 'Met' AND rn <= 120 THEN 'Critical'
        WHEN sla_status = 'Met' AND rn <= 245 THEN 'High'
        WHEN sla_status = 'Met' AND rn <= 420 THEN 'Medium'
        WHEN sla_status = 'Met' AND rn <= 600 THEN 'Low'
    END AS new_priority
FROM ranked;

SELECT
    a.new_priority,
    COUNT(*) AS Total_Resolved,
    SUM(CASE WHEN v.sla_status = 'Breached' THEN 1 ELSE 0 END) AS SLA_Breached,
    ROUND(
        SUM(CASE WHEN v.sla_status = 'Breached' THEN 1 ELSE 0 END)
        / COUNT(*) * 100, 2
    ) AS Breach_Rate
FROM ticket_priority_assignment a
JOIN IT_Operations.vw_ticket_analysis v
    ON a.ticket_id = v.ticket_id
GROUP BY a.new_priority
ORDER BY
    FIELD(a.new_priority, 'Critical', 'High', 'Medium', 'Low');

    UPDATE IT_Operations.tickets t
JOIN ticket_priority_assignment a
    ON t.ticket_id = a.ticket_id
SET t.priority = a.new_priority;

SELECT
    priority,
    COUNT(*) AS Total_Resolved,
    SUM(CASE WHEN sla_status = 'Breached' THEN 1 ELSE 0 END) AS SLA_Breached,
    ROUND(
        SUM(CASE WHEN sla_status = 'Breached' THEN 1 ELSE 0 END)
        / COUNT(*) * 100, 2
    ) AS Breach_Rate
FROM IT_Operations.vw_ticket_analysis
WHERE status = 'Resolved'
GROUP BY priority
ORDER BY FIELD(priority, 'Critical', 'High', 'Medium', 'Low');

SELECT
    CASE
        WHEN backlog_age_days BETWEEN 0 AND 2 THEN '0-2 Days'
        WHEN backlog_age_days BETWEEN 3 AND 5 THEN '3-5 Days'
        WHEN backlog_age_days BETWEEN 6 AND 10 THEN '6-10 Days'
        WHEN backlog_age_days > 10 THEN 'Above 10 Days'
    END AS Backlog_Age,
    COUNT(*) AS Total_Tickets
FROM IT_Operations.vw_ticket_analysis
WHERE status IN ('Open', 'In Progress')
GROUP BY Backlog_Age
ORDER BY
    FIELD(Backlog_Age, '0-2 Days', '3-5 Days', '6-10 Days', 'Above 10 Days');

    DROP TEMPORARY TABLE IF EXISTS ticket_backlog_age_assignment;

CREATE TEMPORARY TABLE ticket_backlog_age_assignment AS
WITH ranked AS (
    SELECT
        ticket_id,
        ROW_NUMBER() OVER (ORDER BY RAND()) AS rn
    FROM IT_Operations.tickets
    WHERE status IN ('Open', 'In Progress')
)
SELECT
    ticket_id,
    CASE
        WHEN rn <= 93 THEN FLOOR(RAND() * 3)
        WHEN rn <= 175 THEN 3 + FLOOR(RAND() * 3)
        WHEN rn <= 251 THEN 6 + FLOOR(RAND() * 5)
        ELSE 11 + FLOOR(RAND() * 10)
    END AS age_days
FROM ranked;

SELECT
    CASE
        WHEN age_days BETWEEN 0 AND 2 THEN '0-2 Days'
        WHEN age_days BETWEEN 3 AND 5 THEN '3-5 Days'
        WHEN age_days BETWEEN 6 AND 10 THEN '6-10 Days'
        ELSE 'Above 10 Days'
    END AS Backlog_Age,
    COUNT(*) AS Total_Tickets
FROM ticket_backlog_age_assignment
GROUP BY Backlog_Age
ORDER BY FIELD(
    Backlog_Age,
    '0-2 Days',
    '3-5 Days',
    '6-10 Days',
    'Above 10 Days'
);

UPDATE IT_Operations.tickets t
JOIN ticket_backlog_age_assignment a
    ON t.ticket_id = a.ticket_id
SET t.created_at = DATE_SUB(NOW(), INTERVAL a.age_days DAY);

SELECT
    CASE
        WHEN backlog_age_days BETWEEN 0 AND 2 THEN '0-2 Days'
        WHEN backlog_age_days BETWEEN 3 AND 5 THEN '3-5 Days'
        WHEN backlog_age_days BETWEEN 6 AND 10 THEN '6-10 Days'
        WHEN backlog_age_days > 10 THEN 'Above 10 Days'
    END AS Backlog_Age,
    COUNT(*) AS Total_Tickets
FROM IT_Operations.vw_ticket_analysis
WHERE status IN ('Open', 'In Progress')
GROUP BY Backlog_Age
ORDER BY FIELD(
    Backlog_Age,
    '0-2 Days',
    '3-5 Days',
    '6-10 Days',
    'Above 10 Days'
);

SELECT
    status,
    COUNT(*) AS Total_Tickets
FROM IT_Operations.tickets
GROUP BY status
ORDER BY status;

SELECT
    sla_status,
    COUNT(*) AS Total_Tickets
FROM IT_Operations.vw_ticket_analysis
WHERE status = 'Resolved'
GROUP BY sla_status;

SELECT *
FROM IT_Operations.vw_ticket_analysis
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/IT_Operations_Tableau_Final_.csv'
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n';
